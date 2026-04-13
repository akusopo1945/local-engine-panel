<?php
/**
 * LOCAL PANEL ENGINE API v3.8.0
 * Refactored for Clean Code & Maintainability
 */

header('Content-Type: application/json');

class LocalPanelAPI {
    private $configDir = '/etc/nginx/sites-available';
    private $scriptPath = '/var/www/html/local-panel/bin/setup-project.sh';
    private $protectedId = 'local-panel';

    public function handleRequest() {
        $method = $_SERVER['REQUEST_METHOD'];
        
        try {
            if ($method === 'GET') {
                return $this->getServices();
            } elseif ($method === 'POST') {
                return $this->deployProject();
            }
            throw new Exception("Method not allowed", 405);
        } catch (Exception $e) {
            http_response_code($e->getCode() ?: 500);
            return ['status' => 'error', 'message' => $e->getMessage()];
        }
    }

    private function getServices() {
        $projects = [$this->getSystemNode()];

        if (is_dir($this->configDir)) {
            $files = scandir($this->configDir);
            foreach ($files as $file) {
                if ($this->shouldSkipFile($file)) continue;
                
                $project = $this->parseNginxConfig($file);
                if ($project) $projects[] = $project;
            }
        }
        return ['status' => 'success', 'data' => $projects];
    }

    private function getSystemNode() {
        return [
            'id' => $this->protectedId,
            'name' => 'LOCAL PANEL',
            'server_name' => $_SERVER['HTTP_HOST'] ?? 'localhost',
            'target' => 'Root: /var/www/html/local-panel',
            'port' => '80',
            'type' => 'SYSTEM/PANEL',
            'hierarchy' => 'DIRECT',
            'is_protected' => true
        ];
    }

    private function shouldSkipFile($file) {
        $ignored = ['.', '..', 'default', 'ROUTINGAN'];
        if (strpos($file, '.') === 0) return true;
        foreach ($ignored as $i) {
            if (strpos($file, $i) !== false) return true;
        }
        return false;
    }

    private function parseNginxConfig($file) {
        $path = $this->configDir . '/' . $file;
        $content = @file_get_contents($path);
        if (!$content) return null;

        preg_match('/listen\s+(\d+);/', $content, $mPort);
        preg_match('/server_name\s+([^;]+);/', $content, $mSn);
        preg_match('/root\s+([^;]+);/', $content, $mRoot);
        preg_match('/proxy_pass\s+([^;]+);/', $content, $mProxy);

        $serverName = $mSn ? trim($mSn[1]) : 'Unknown';
        $target = $mProxy ? 'Proxy: ' . trim($mProxy[1]) : ($mRoot ? 'Root: ' . trim($mRoot[1]) : 'Unknown');

        return [
            'id' => $file,
            'name' => strtoupper(str_replace(['.conf', '-'], [' ', ' '], $file)),
            'server_name' => $serverName,
            'target' => $target,
            'port' => $mPort ? trim($mPort[1]) : '80',
            'type' => $this->detectType($content, $target),
            'hierarchy' => preg_match('/(nip\.io|sslip\.io)/', $serverName) ? 'WORKER' : 'DIRECT',
            'is_protected' => false
        ];
    }

    private function detectType($content, $target) {
        if (strpos($content, 'proxy_pass') !== false) return 'PROXY';
        if (strpos($content, 'fastcgi_pass') !== false) return 'PHP';
        if (strpos($content, 'astro') !== false || strpos($target, 'dist') !== false) return 'ASTRO/STATIC';
        return 'STATIC';
    }

    private function deployProject() {
        $input = json_decode(file_get_contents('php://input'), true);
        
        $name = preg_replace('/[^a-zA-Z0-9-]/', '', $input['project_name'] ?? '');
        $sub = preg_replace('/[^a-zA-Z0-9-]/', '', $input['subdomain'] ?? '');
        $token = $input['token'] ?? '';
        $ssl = ($input['ssl'] ?? false) ? 'true' : 'false';

        if ($name === $this->protectedId) throw new Exception("Access Denied: Protected Node");
        if (!$name || !$sub || !$token) throw new Exception("Missing required parameters");

        $cmd = sprintf("sudo %s %s %s %s %s 2>&1", 
            $this->scriptPath, 
            escapeshellarg($name), 
            escapeshellarg($sub), 
            escapeshellarg($token), 
            escapeshellarg($ssl)
        );

        exec($cmd, $output, $code);

        return [
            'status' => ($code === 0) ? 'success' : 'error',
            'message' => ($code === 0) ? "Deployment Successful" : "Deployment Failed",
            'output' => $output
        ];
    }
}

$api = new LocalPanelAPI();
echo json_encode($api->handleRequest());
