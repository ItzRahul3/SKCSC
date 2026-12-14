"use client";

import { Suspense, useEffect, useState } from "react";
import { Canvas } from "@react-three/fiber";
import { Stars, useAnimations, useGLTF } from "@react-three/drei";
import type { Group } from "three";

function BlackHoleModel() {
  const gltf = useGLTF("/models/BlackHole_Realistic.glb");
  const { actions } = useAnimations(gltf.animations, gltf.scene as Group);
  const [reducedMotion, setReducedMotion] = useState(false);

  useEffect(() => {
    const media = window.matchMedia("(prefers-reduced-motion: reduce)");
    const update = () => setReducedMotion(media.matches);
    update();
    media.addEventListener("change", update);
    return () => media.removeEventListener("change", update);
  }, []);

  useEffect(() => {
    const action = actions["DiskRotation"];
    if (!action) return;
    if (reducedMotion) action.stop();
    else action.reset().play();
    return () => { action.stop(); };
  }, [actions, reducedMotion]);

  return (
    <group position={[0, 0, 0]}>
      <primitive object={gltf.scene} scale={0.15} />
    </group>
  );
}

export function SpaceScene() {
  return (
    <div className="absolute inset-0 -z-0 opacity-95" aria-label="Animated 3D black hole in deep space">
      <Canvas
        camera={{ position: [0, 0, 4.7], fov: 43 }}
        dpr={[1, 1.5]}
        gl={{ antialias: true, alpha: true }}
      >
        <ambientLight intensity={0.7} />
        <pointLight position={[3, 3, 4]} intensity={22} color="#64b5ff" />
        <pointLight position={[-3, -2, 2]} intensity={8} color="#ff9b52" />
        <Suspense fallback={null}>
          <Stars radius={65} depth={45} count={1500} factor={2.8} fade speed={0.35} />
          <BlackHoleModel />
        </Suspense>
      </Canvas>
    </div>
  );
}

useGLTF.preload("/models/BlackHole_Realistic.glb");
