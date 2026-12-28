package com.skillbridge.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class HomeController {

    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("appName", "SkillBridge AI");
        model.addAttribute("tagline", "Intelligent Peer Skill Exchange, Learning Tracking & Recovery Platform");
        return "index";
    }
}
