#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let a(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let fr=meta.at("document_language",default:"en")=="fr" or meta.lang_code=="fr"
  let society=meta.at("stream",default:"advantage")=="society"
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sections=if fr {(
    ("Contexte", ("Expliquez le problème à résoudre. Faites valoir l’importance du sujet et la nécessité d’élaborer de nouveaux concepts ou de nouvelles orientations.", "Énoncez les objectifs du projet et expliquez brièvement les retombées et les résultats escomptés.", "Situez la recherche proposée par rapport aux autres efforts déployés et aux autres travaux de recherche de pointe menés dans le domaine.",)),
    ("Partenariat", ("Énumérez tous les organismes partenaires qui participeront au projet. Pour chaque organisme partenaire, décrivez les activités de base que l’organisme mènera et précisez comment elles cadrent avec le projet. Expliquez pourquoi l’organisme a besoin du projet proposé et faites état de son expérience connexe, notamment les efforts qu’il a déployés jusqu’à présent pour résoudre le problème.", "Décrivez le rôle actif que remplira chaque organisme partenaire dans le projet, p. ex., formulation des questions de recherche, conception du plan de recherche, collaboration ou contribution aux activités de recherche, cosupervision des stagiaires et suivi des progrès.", "Expliquez comment les organismes partenaires transposeront, exploiteront ou mettront en application les résultats de la recherche pour obtenir les résultats escomptés.", "Expliquez la valeur et l’importance de la participation de chaque organisme partenaire et de ses autres contributions en nature aux fins de l’obtention des résultats escomptés. S’il y a lieu, expliquez en quoi la combinaison des organismes partenaires est avantageuse pour le projet.",)),
    ("Plan de recherche", ("Présentez les objectifs de la recherche et les résultats escomptés. Décrivez les activités et la méthode de recherche ainsi que le plan d’expérience prévus.", "Indiquez le temps nécessaire (dates approximatives) pour réaliser les activités pour chaque jalon et livrable. Vous pouvez utiliser à cette fin un graphique de Gantt, un tableau ou un diagramme.", "Décrivez comment l’équité, la diversité et l’inclusion sont prises en compte et intégrées, le cas échéant, dans le processus de recherche (par exemple, la formulation des questions de recherche, la conception du plan de recherche, le choix de la méthodologie, l’analyse ainsi que l’interprétation et la diffusion des résultats).",)),
    ("Équipe", ("Indiquez le nom de la candidate ou du candidat et des cocandidates ou cocandidats (s’il y a lieu) ainsi que celui des membres clés du personnel des organismes partenaires et des autres membres clés du personnel d’établissements postsecondaires qui participeront au projet. Expliquez comment les connaissances, l’expertise, l’expérience et les contributions de chacune de ces personnes cadrent avec le projet proposé et décrivez leur rôle dans ce contexte ainsi que leurs capacités en matière de formation et de mentorat des stagiaires.", "Décrivez brièvement le plan de gestion du projet ainsi que les qualifications, les rôles et les responsabilités des membres de l’équipe qui participeront à sa mise en œuvre.",)),
    ("Plan de formation", ("Expliquez les expériences d’apprentissage qu’offrira le projet, notamment la nature des interactions entre les stagiaires (étudiantes et étudiants de 1er, 2e et 3e cycles ainsi que chercheuses et chercheurs de niveau postdoctoral) et les organismes partenaires.", "Indiquez les compétences en recherche et les compétences professionnelles que les stagiaires acquerront grâce à ces expériences et au rôle qu’elles ou ils rempliront dans le cadre du projet.", "Expliquez comment les compétences en recherche et les compétences professionnelles acquises par les stagiaires les prépareront à leur future carrière.", "Décrivez les enjeux sur le plan de l’équité, de la diversité et de l’inclusion que présente le milieu de formation propre au projet et indiquez les pratiques concrètes que vous mettrez en œuvre pour les surmonter. Le CRSNG vous invite à fournir des données probantes à l’appui des pratiques proposées et à expliquer comment vous surveillerez les indicateurs de réussite non démographiques et adapterez les mesures en conséquence.",)),
    ("Retombées et avantages pour le Canada", ("Expliquez comment et dans quelle mesure la recherche proposée créera de nouvelles connaissances dans les disciplines des sciences naturelles ou du génie ou, encore, permettra de développer et de faire progresser de nouvelles technologies.", "Compte tenu des utilisations prévues des résultats de la recherche par les organismes partenaires, expliquez comment le projet se traduira par la création ou l’amélioration de technologies, de produits, de procédés, de services, de politiques, de normes ou de règlements au Canada.", "Expliquez comment et dans quelle mesure les résultats escomptés du projet généreront des avantages économiques, environnementaux ou sociaux pour le Canada et la population canadienne.",)),
  )} else {(
    ("Background", ("Explain the challenge to be addressed, the importance of the topic and the need for new concepts or directions.", "Outline the objectives of the project and briefly explain its anticipated outcomes and impact.", "Position the proposed research relative to other efforts and to the state-of-the-art.",)),
    ("Partnership", ("List all partner organizations participating in the project. For each, describe their core activities and how they align with the project, their need for the proposed project, and their experience related to it, such as efforts to date to address the challenge.", "Describe each partner organization’s active role in the project, including defining the research questions, designing the research plan, collaborating or contributing to the research activities, co-supervising trainees and monitoring progress.", "Describe how the partner organizations will translate, mobilize and/or apply the research results to achieve the intended outcomes.", "Explain the value and importance of each partner organization’s involvement and other in-kind contributions to achieving the project’s intended outcomes. If applicable, discuss how the combination of partner organizations is beneficial to the project.",)),
    ("Research plan", ("Specify the research objectives and expected results. Describe the planned research activities, methodology and experimental design.", "Provide approximate timelines for the activities, milestones and deliverables. You may use a Gantt chart, table or diagram.", "Describe how equity, diversity and inclusion are considered in the research process (e.g., research questions, design, methodology, analysis, interpretation and dissemination of results) and how these considerations are integrated where relevant.",)),
    ("Team", ("List the applicant, any co-applicants, key participating staff of the partner organizations and any other key academic team members. For each, explain how their knowledge, expertise, experience and contributions align with the proposed project and describe their role in the project, as well as their roles and capabilities in training and mentoring trainees.", "Briefly describe the plan for managing the project, along with the qualifications, roles and responsibilities of the team members involved in this respect.",)),
    ("Training plan", ("Describe the learning experiences the project will provide, including the nature of interactions between trainees (undergraduate and graduate students, postdoctoral researchers) and partner organizations.", "Describe the research and professional skills that trainees will develop through these experiences and through their roles in the project.", "Explain how the research and professional skills gained by the trainees will prepare them for their future careers.", "Describe challenges to equity, diversity and inclusion in the context of your project’s training environment and specify concrete practices you will implement to address them. You are encouraged to cite evidence supporting the proposed practices and to describe how you will monitor and adapt your actions based on non-demographic indicators of success.",)),
    ("Impact and benefits to Canada", ("Explain how and the extent to which the proposed research will generate new knowledge in the natural sciences or engineering disciplines and/or develop or advance new technologies.", "Considering the partner organizations’ plans to use the research results, discuss how the project will lead to new or improved technologies, products, processes, services, policies, standards or regulations in Canada.", "Describe how and the extent to which the project’s intended outcomes will lead to economic, environmental, and/or other societal benefits to Canada and Canadians.",)),
  )}
  let references=if fr {
("Références", ("Utilisez cette section pour présenter la liste des références bibliographiques utiles. Ne renvoyez pas vers des sites Web les lectrices et lecteurs qui souhaitent en savoir plus sur votre proposition. N’insérez pas d’hyperliens dans cette section.", "Les pages de références ne sont pas prises en compte dans le nombre de pages.",))
  } else {
("References", ("Use this section to provide a list of relevant literature references. Do not refer readers to websites for additional information on your proposal. Do not introduce hyperlinks.", "These pages are not included in the page count.",))
  }
  let impact=if fr {
("Subventions Société du programme Alliance : Proposition de valeur concernant les retombées publiques", ("Décrivez le problème que le projet vise à résoudre et expliquez les retombées sociétales prévues des résultats de la recherche. Faites état des connaissances techniques qui seront créées.", "Décrivez les obstacles actuels qui entravent la mise au point d’une solution ainsi que la stratégie novatrice proposée pour résoudre le problème. Expliquez pourquoi et en quoi l’équipe de recherche et les organismes partenaires sont bien placés pour s’y attaquer.", "Expliquez comment la conception du projet permettra de prendre en considération les besoins des utilisatrices et utilisateurs finaux et des responsables de la mise en œuvre des résultats. Expliquez les mesures prévues pour faire participer les groupes du réseau d’organismes partenaires afin d’obtenir des retombées et des résultats optimaux.", "Expliquez en quoi les résultats du projet auront des retombées non seulement pour les organismes partenaires, mais aussi pour la société. Expliquez comment les personnes ou les groupes intéressés pourront être informés des produits, des services ou des politiques qui découleront des travaux de recherche et comment ils les utiliseront.",))
  } else {
("Alliance Society: Public impact value proposition", ("Describe the issue the project aims to address and explain the societal impact the project results will have. Describe the new technical knowledge that will be generated.", "Describe the current barriers impeding a solution and the proposed novel strategy for addressing the issue. Explain why and how the research team and partner organizations are positioned to address the challenge.", "Describe how the project is designed to take into account the needs of end-users and implementers. Outline the project’s plan to involve groups in your partner organizations’ network to achieve optimal results and impact.", "Explain how the project outcomes will reach beyond the partner organizations to impact society. Describe the ways in which interested individuals or groups will be able to learn about and use the products, services or policies that stem from this research",))
  }
  let ip=if fr {
("Subventions Société du programme Alliance : PLAN DE GESTION DE LA PROPRIÉTÉ INTELLECTUELLE", ("Expliquez en quoi le plan de gestion de la propriété intellectuelle permet aux organismes et groupes visés par les changements sociétaux d’utiliser les résultats du projet sans aucun obstacle. Traitez de la gestion de la propriété intellectuelle et, s’il y a lieu, de la commercialisation des résultats du projet. Décrivez le plan de protection de la propriété intellectuelle et expliquez comment il permet de trouver le juste équilibre entre les intérêts des partenaires du projet et l’objectif de générer des retombées pour la société en général. Traitez des avantages directs pour les partenaires, des résultats globaux du projet et des avantages pour les organismes et groupes de parties intéressées externes.",))
  } else {
("Alliance Society: Intellectual Property Management Plan", ("Explain how the project’s intellectual property management plan allows organizations and groups affected by the societal change to use the results without any barriers. Discuss the management of intellectual property and, if relevant, the commercialization of your project outcomes. Describe the intellectual property protection plan and explain how it balances the interests of project partners with the goal of achieving broad public benefit. Consider direct benefits to partners, broader project outcomes, and benefits to external organizations and stakeholder groups.",))
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  // Use the official attachment standards: 12 point Times New Roman, single-spaced.
  set page(paper:"us-letter",margin:0.75in,header:align(right,{text(size:8pt,[Unclassified | Non-classifié]);linebreak();name}),footer:context align(right,text(size:9pt,[#if fr{"Page"}else{"Page"} #counter(page).display("1") #if fr{"de"}else{"of"} #counter(page).final().first()])),header-ascent:9pt,footer-descent:8pt)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,fill:black,lang:if fr{"fr"}else{"en"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:6pt,justify:false)
  set heading(numbering:none,outlined:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:9pt,below:3pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular")
  show link:it=>it.body
  set list(indent:0pt,body-indent:12pt,spacing:2pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.caption:set align(left)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:2pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  let instructions(items)=block(width:100%,fill:rgb("#F2F2F2"),inset:(x:2pt,y:2pt),breakable:true,list(..items.map(x=>[#x]),tight:true))
  let section(entry,answer)={
    heading(level:1,upper(entry.first()))
    instructions(entry.last())
    if has(answer){answer}
  }
  section(sections.at(0),{
    if has(a("abstract")){a("abstract");parbreak()}
    if has(a("background")){a("background")}
  })
  section(sections.at(1),a("partnership"))
  section(sections.at(2),{
    if has(a("body")){a("body")}
    // There is no independent appendix in the application attachment.
    if has(a("appendix")){parbreak();a("appendix")}
  })
  section(sections.at(3),a("team"))
  section(sections.at(4),a("training"))
  section(sections.at(5),a("benefits"))
  pagebreak(weak:true)
  section(references,{
    if has(a("bibliography")){
      render-bib(a("bibliography"),size:12pt,leading:2pt,entry-spacing:2pt)
    }
  })
  if society {
    pagebreak(weak:true)
    heading(level:1,upper(impact.first()))
    let answers=("public-value-1","public-value-2","public-value-3","public-value-4")
    for (i,b) in impact.last().enumerate(){
      instructions((b,))
      if has(a(answers.at(i))){a(answers.at(i))}
    }
    pagebreak(weak:true)
    section(ip,a("ip-management"))
  }
}
