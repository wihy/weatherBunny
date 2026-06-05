package com.weatherbunny.core.domain

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class OutfitEngineTest {
    @Test
    fun tempBands() {
        assertEquals("厚羽绒服天", OutfitEngine.recommend(-5.0, Condition.CLEAR).titleZh)
        assertEquals("厚羽绒服天", OutfitEngine.recommend(0.0, Condition.CLEAR).titleZh)
        assertEquals("外套天", OutfitEngine.recommend(10.0, Condition.CLEAR).titleZh)
        assertEquals("薄外套天", OutfitEngine.recommend(15.0, Condition.CLEAR).titleZh)
        assertEquals("长袖T恤天", OutfitEngine.recommend(25.0, Condition.CLEAR).titleZh)
        assertEquals("短袖短裤天", OutfitEngine.recommend(30.0, Condition.CLEAR).titleZh)
    }

    @Test
    fun rainAddsUmbrella() {
        assertTrue(OutfitEngine.recommend(20.0, Condition.RAIN).items.contains("雨伞"))
        assertTrue(OutfitEngine.recommend(20.0, Condition.STORM).items.contains("雨伞"))
    }

    @Test
    fun snowAddsBoots() {
        assertTrue(OutfitEngine.recommend(-2.0, Condition.SNOW).items.contains("保暖靴"))
    }

    @Test
    fun windAddsWindproof() {
        assertTrue(OutfitEngine.recommend(15.0, Condition.CLOUDY, windKph = 35.0)
            .items.contains("防风外套"))
        assertFalse(OutfitEngine.recommend(15.0, Condition.CLOUDY, windKph = 10.0)
            .items.contains("防风外套"))
    }

    @Test
    fun nightAccessory() {
        assertTrue(OutfitEngine.recommend(20.0, Condition.CLEAR, isDay = false)
            .items.contains("夜间反光挂饰"))
    }

    @Test
    fun bunnyVariants() {
        assertEquals(BunnyVariant.SUNNY, OutfitEngine.bunnyFor(Condition.CLEAR))
        assertEquals(BunnyVariant.CLOUDY, OutfitEngine.bunnyFor(Condition.FOG))
        assertEquals(BunnyVariant.RAINY, OutfitEngine.bunnyFor(Condition.STORM))
        assertEquals(BunnyVariant.SNOWY, OutfitEngine.bunnyFor(Condition.SNOW))
    }
}
