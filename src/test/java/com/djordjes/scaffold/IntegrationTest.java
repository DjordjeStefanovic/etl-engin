package com.djordjes.scaffold;

import com.djordjes.scaffold.config.AsyncSyncConfiguration;
import com.djordjes.scaffold.config.EmbeddedRedis;
import com.djordjes.scaffold.config.EmbeddedSQL;
import com.djordjes.scaffold.config.JacksonConfiguration;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import org.springframework.boot.test.context.SpringBootTest;

/**
 * Base composite annotation for integration tests.
 */
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@SpringBootTest(classes = { EtlEnGinApp.class, JacksonConfiguration.class, AsyncSyncConfiguration.class })
@EmbeddedRedis
@EmbeddedSQL
public @interface IntegrationTest {}
