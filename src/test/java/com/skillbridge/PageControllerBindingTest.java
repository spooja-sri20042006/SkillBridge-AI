package com.skillbridge;

import com.skillbridge.controller.PageController;
import com.skillbridge.model.User;
import com.skillbridge.security.CsrfUtil;
import com.skillbridge.service.AuthService;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.servlet.view.InternalResourceViewResolver;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class PageControllerBindingTest {

    @Test
    void registerPostBindsExplicitFormParametersAndRedirects() throws Exception {
        AuthService authService = mock(AuthService.class);
        User created = new User();
        created.setId(42L);
        created.setFullName("Pooja R");
        created.setEmail("pooja.test@skillbridge.edu");
        created.setRole("STUDENT");

        when(authService.register("Pooja R", "pooja.test@skillbridge.edu", "SkillBridge@123", "CSE", 4, "Tamil"))
                .thenReturn(created);

        PageController controller = new PageController(authService, null, null, null, null);
        MockMvc mockMvc = MockMvcBuilders.standaloneSetup(controller)
                .setViewResolvers(new InternalResourceViewResolver("/WEB-INF/views/", ".jsp"))
                .build();

        MockHttpSession session = new MockHttpSession();
        String csrf = CsrfUtil.getOrCreateToken(session);

        MvcResult getResult = mockMvc.perform(get("/register").session(session))
                .andExpect(status().isOk())
                .andReturn();
        assertNotNull(getResult.getModelAndView());
        assertEquals("register", getResult.getModelAndView().getViewName());
        assertNotNull(getResult.getModelAndView().getModel().get("csrfToken"));

        mockMvc.perform(post("/register").session(session)
                        .param("fullName", "Pooja R")
                        .param("email", "pooja.test@skillbridge.edu")
                        .param("password", "SkillBridge@123")
                        .param("department", "CSE")
                        .param("academicYear", "4")
                        .param("preferredLanguage", "Tamil")
                        .param(CsrfUtil.PARAM_NAME, csrf))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/dashboard"));
    }
}
