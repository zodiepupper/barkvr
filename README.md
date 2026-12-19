<h1 align="center">
    <img src="./barkvr-system/assets/new/small capsule.png" width="80%"/>
    <!-- <br> -->
    <!-- <strong>BarkVR</strong> -->
    <br>
    <a href="https://discord.gg/VW9qhmjuXM">Discord</a> | 
    <a href="https://matrix.to/#/#pupperdev:matrix.pupper.dev">Matrix</a> | 
    <a href="https://store.steampowered.com/app/3637410/barkvr/">Steam</a>
</h1>

BarkVR is an open-source and decentralized social XR creativity tool, built
upon the solid foundation of Godot 4.x.

> [!WARNING]
> Please keep in mind that this software is not secure in its current state. It
> is a completely open tool that exposes Godot functionality to you and any other
> user you connect to. This will likely remain true until the first alpha. The
> first alpha will contain security and network sync exclusions to allow you to
> prevent users from pushing code to your device unless you clearly and
> explicitly allow it. But those features are not ready yet.

## Status:
The project will be releasing an alpha build shortly. Please feel free to
support the project however you wish, or not at all.

<div align="center">
<a href="https://www.patreon.com/pupperdev">Patreon</a> | 
<a href="https://ko-fi.com/zodiepupper">Ko-Fi</a> | 
<a href="https://liberapay.com/zodiepupper">Liberapay</a> 
</div>

## Get Started:
barkvr builds can be downloaded from the releases section on github, or on barkvr.dev (builds will be uploaded soon there), or steam.

To work on barkvr, all you need to do is clone the repo and open it in the latest version of Godot.
We aim to keep the project as accessible to contributors as possible.

The quickest way to export the project for all platforms is to run the `exports/create_release_packages.sh`
This will build all currently suppported platforms.

## Core Focus:
- **Accessibility**: Making BarkVR welcoming to everyone, regardless of
  background or ability.
- **Decentralized Design**: Giving users the freedom to create without borders and no reliance on a login system.
- **User Empowerment**: Providing users with complete control over their
  creations.
- **Open Design**: Welcoming collaboration, transparency, and teaching to evolve BarkVR
  together.
- **Social VR**: Creating a space where connections thrive beyond physical
  limits, fostering shared experiences and boundless imagination.

We are working to incorporate technologies like Activitypub (and matrix) for
user management, ppfs or any other static file hosting, and WebRTC/QUIC for the peer
connections for our storage solution. This means the whole platform is
completely open and capable of being run/hosted without any reliance on the
maintainers.

## Features:
- [X] Real-time networked scene editing of any object in the shared Godot scene
- [X] Real-time voice over IP, using the gdopus utility
- [X] Real-time GDScript loading (a virtual scripting environment is planned for the future for security)
- [X] Runtime import of any asset supported by Godot with some extensions (vrm, gltf, fbx, images, audio)
- [ ] Full-fledged chat and call system through matrix (calling features are still partially **WIP**)
- [X] Spatialized VoIP using Opus
- [ ] Full peer-to-peer mesh networking with WebRTC with PAXOS state resolution (PAXOS library **WIP**)
- [ ] Generative audio tools (can load samples, act as a modular synthesizer/FM-synth | **WIP**)
- [ ] Full modeling, rigging, and texturing tool-set (supports voxel based mesh drawing | **WIP**)

# Contributing
All contributions are welcome, whether that's through GitHub issues, messaging
contributors (especially zodiepupper, so I can organize things correctly)
directly, emailing the support email barkvrsupport@pupper.dev, or submitting
PRs!!

## Rules:
- Contributions should be presented, and handled in all aspects with respect
  and compassion for all involved.
- Contributions and statements made by contributions should:
    - MUST NOT be hateful, or made with the intention of causing harm
    - MUST NOT be discriminatory against any specific type of person
    - MUST NOT be in support or in the interest of any Nazi ideals, hateful
      rhetoric, or suggesting ill fate on any group

> [!IMPORTANT]
> This is **not** a place for politics that are unrelated to this project, and
> it is not a place for people to be hateful. If you contribute here, you are
> expected to treat others with kindness, love, and respect in all ways. If you
> don't give it, you don't deserve it.

## Guidelines:

- **In-Code Documentation**:
    - SHOULD be clear and concise
    - SHOULD NOT expect the reader to have prior knowledge about the project
      (within reason)
- **Commit Messages**:
    - SHOULD be straight to the point
    - SHOULD reasonably say what was done (and if applicable, why) 
- **Pull Requests**:
    - SHOULD be concisely state what is being changed as the title
    - SHOULD have a description that is as detailed as an Issue regarding the
      same topic would be
    - SHOULD contain 1 commit per discrete change
    - SHOULD focus on a single bug/issue/feature request and solving it quickly
- **Issues**:
    - SHOULD be concise and explain the problem 
    - SHOULD explain the expected end result
- **GenAI Usage**:
    - Contributions MUST NOT contain LLM generated content. For further
      discussion along this topic, please contact zodiepupper directly.

> [!TIP]
> It is recommended that Issues be conversational and informal, but formal is
> also fine. Don't be shy!

## for support, help, or anything really:
email:
[barkvrsupport@pupper.dev](mailto:barkvrsupport@pupper.dev)
fax:
[+1-208-848-3252](tel:+12088483252)

# Thank you for being here, thank you for being interested

## Let's make something cool together!!

### For latest, look at the "dev" branch!
