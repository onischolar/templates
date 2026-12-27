#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let at(k)={
    let raw=slots.at(k,default:none)
    if k=="bibliography" or raw in (none,[],[ ],""){raw}else{
      show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
      raw
    }
  }
  let has(x)=x not in (none,"",[],[ ],())
  let get(k,d:"")=meta.at(k,default:d)
  let fr=get("document_language",d:"en")=="fr" or meta.lang_code=="fr"
  let months=get("timeline_period",d:"weekly")!="weekly"
  let years=if get("timeline_period")=="two"{2}else if get("timeline_period")=="three"{3}else if get("timeline_period")=="four"{4}else if get("timeline_period")=="five"{5}else{1}
  let periods=if months{12*years}else{52}
  let blue=rgb("#005FAF")
  let labels=if fr {(
    "title": ("Proposition de recherche Accélération",),
    "intern": ("1. Résumé des stagiaires et unités de stage",),
    "workplan": ("1.A. Plan de travail proposé par unités de stage (US) :\n\nVeuillez indiquer le nom de chaque stagiaire (inscrire « à déterminer » si inconnu), le niveau académique et le nombre d’unités de stage (US) associées à chaque stagiaire. Ce tableau fournit une vue d’ensemble du projet de recherche proposé et des informations sur le, la ou les stagiaires. Notez que chaque US correspond à un stage de 4 ou 6 mois. Veuillez consulter le Guide Accélération : Rédiger votre demande pour plus d'informations.",),
    "research": ("2. Description de la recherche proposée",),
    "summary": ("2.1 Sommaire du projet :", "Veuillez fournir :", "un aperçu du problème de recherche;", "une description détaillée des principales activités de l’organisation partenaire et du ou des défis que le partenaire vise à résoudre à travers ce projet;", "une description des avantages sociaux ou économiques attendus du projet pour la ou les organisations partenaires.", "Notez que cette section servira à recruter des évaluatrices et évaluateurs. (Maximum de 300 mots)",),
    "context": ("2.2 Contexte du projet :", "Problème ou question de recherche : Énoncez clairement le problème ou la question de recherche que votre projet tente d’étudier et/ou de résoudre. (Maximum de 50 mots)", "Renseignements généraux et revue de travaux antérieurs pertinents : Fournissez une revue de la littérature suffisante pour contextualiser l'importance du problème ou de la question de recherche, en incorporant des citations pertinentes. Des références bibliographiques spécialisées doivent être citées dans le texte en utilisant le style propre à votre domaine et énumérées à la section « Références » ci-dessous. Les évaluatrices ou évaluateurs doivent comprendre l'état de l'art et les lacunes en matière de connaissances dans le domaine de recherche qui sera abordé par les objectifs du projet de recherche. (Minimum de 500 mots)",),
    "objectives": ("2.3 Objectifs généraux du projet :", "Précisez l’objectif général du projet.",),
    "timeline": ("2.4 Sous-objectifs et calendrier du projet :", "Veuillez remplir le tableau approprié ci-dessous selon la durée de votre projet (un an ou moins, ou plus d’un an) et supprimer l’autre.",),
    "single-year": ("Calendrier des projets d’une durée d’un an ou moins :", "Fournissez une liste des sous-objectifs et des tâches respectives que vous avez prévues pour atteindre le·s objectif·s global·aux du projet.", "Indiquez quand chaque tâche sera effectuée et par quelle personne stagiaire. Indiquez le nom de chaque stagiaire ou le niveau académique et le numéro si les stagiaires n’ont pas encore été identifié·es. Par exemple, si vous avez deux étudiant·es au doctorat, inscrivez « PhD 1 » et « PhD 2 ».", "Marquez d'un ‘x’ la ou les semaine(s) prévue(s) ou surlignez les cases appropriées.", "Veillez à ce qu’il n’y ait pas de lacunes dans le calendrier et à ce que les efforts requis pour accomplir chaque tâche conviennent au temps alloué à chaque stagiaire.", "Veillez à ce que des tâches soient assignées à chaque stagiaire.", "Vous pouvez ajouter ou supprimer des lignes/colonnes du tableau si nécessaire, en fonction du nombre de sous-objectifs, de tâches spécifiques et de la durée de votre projet.",),
    "multi-year": ("Calendrier du projet pour les projets pluriannuels (plus d’un an) :", "Fournissez une liste des sous-objectifs, répartis par mois, que vous avez prévus pour atteindre pour atteindre le·s objectif·s global·aux du projet.", "Indiquez quand chaque tâche sera effectuée et par quelle personne stagiaire. Indiquez le nom de chaque stagiaire ou le niveau académique et le numéro si les stagiaires n’ont pas encore été identifié·es. Par exemple, si vous avez deux étudiant·es au doctorat, inscrivez « PhD 1 » et « PhD 2 ».", "Marquez d'un ‘x’ le ou les mois prévus ou surlignez les cases appropriées.", "Veillez à ce qu’il n’y ait pas de lacunes dans le calendrier et à ce que les efforts requis pour accomplir chaque tâche conviennent au temps alloué à chaque stagiaire.", "Veillez à ce que des tâches soient assignées à chaque stagiaire.", "Vous pouvez ajouter ou supprimer des lignes/colonnes du tableau si nécessaire, en fonction du nombre de sous-objectifs, de tâches spécifiques et de la durée de votre projet.", "* Prenez note que la ou les mêmes personnes stagiaires peuvent être impliquées dans plus d’un sous-objectif et que plusieurs personnes stagiaires peuvent être impliquées dans le ou les mêmes sous-objectifs.",),
    "method": ("2.5 Méthodologie ou approche :", "Décrivez la ou les méthodes qui seront utilisées pour atteindre les objectifs du projet, y compris des détails techniques comme l’équipement, les procédures et/ou les participantes et participants à l’étude.", "Fournissez suffisamment de détails pour que les évaluatrices et évaluateurs puissent déterminer si la méthodologie proposée est appropriée et suffisante pour atteindre les objectifs/sous-objectifs.",),
    "deliverables": ("2.6 Livrables (résultats) :", "Quels résultats de la liste ci-dessous le projet devrait-il produire?", "Veuillez sélectionner toutes les réponses qui s’appliquent. Vous devez sélectionner au moins une réponse.", "Rapports pour l’organisation partenaire", "Présentations pour le personnel de l’organisation partenaire", "Demandes de brevet", "Présentations lors d’une conférence", "Nouveaux outils ou nouvelles méthodes de recherche", "Autres demandes concernant la propriété intellectuelle (droit d’auteur, marque de commerce, conception industrielle)", "Plans de commercialisation d’une nouvelle technologie", "Nouveaux produits ou services", "Occasions permettant à l’organisation partenaire d’embaucher de nouvelles personnes", "Expansion dans de nouveaux marchés", "Publication dans des revues à comité de lecture, des chapitres de livres ou des publications techniques", "Chapitre(s) de thèse", "Si autre, veuillez préciser :",),
    "partner": ("2.7 Interaction avec l’organisation partenaire :", "Veuillez sélectionner une seule option ci-dessous pour indiquer la nature de l’interaction avec l’organisation partenaire.", "Décrivez :", "les activités que la ou les personnes stagiaires effectueront avec l’organisation partenaire;", "les personnes avec lesquelles la ou les personnes stagiaires interagiront directement et la façon dont le personnel de l’organisation partenaire soutiendra le projet;", "les ressources (p. ex, les outils, les données, les installations, etc.) qui seront mises à la disposition de la ou des personnes stagiaires;", "les renseignements sur les installations physiques (emplacement) et/ou la ou les plateforme·s virtuelle·s de l’organisation partenaire où le travail sera effectué.", "Le cas échéant, pour les candidates et les candidats au programme Accélération Entrepreneur, veuillez 1) décrire les activités qui seront réalisées avec l’incubateur préapprouvé, y compris l’interaction prévue avec le personnel de l’incubateur; et 2) indiquer les ressources que l’incubateur préapprouvé fournira, notamment des renseignements sur les ressources, l’expertise et les locaux.", "Décrivez la nature de la supervision académique pendant la période de stage. Précisez le type et la fréquence des interactions (p. ex, réunions, appels téléphoniques, etc.) entre la ou le stagiaire et les personnes responsables de la supervision à l’établissement d’enseignement.", "Décrivez comment le projet s’inscrit dans le cadre des études postsecondaires de la ou des personnes stagiaires et soutient le développement de sa ou leur future·s carrière·s. Par exemple, élargir leur réseau professionnel, acquérir des connaissances dans un contexte commercial ou de recherche appliquée ou développer leurs compétences en matière de résolution de problèmes, de gestion de projets, de pensée créatrice, de communications, etc.",),
    "benefits": ("2.8 Avantage pour l’organisation partenaire et le Canada :", "Expliquez à quels besoins de l’organisation partenaire le projet répond et les avantages qu’il procure au Canada. Veuillez sélectionner toutes les réponses qui s’appliquent. Vous devez sélectionner au moins une réponse.", "Recherche et développement (R&D) pour améliorer un produit ou un processus ou pour commercialiser une innovation", "Meilleure productivité à l’organisation partenaire", "Contribution au développement de talents qualifiés du Canada", "Utilisation des résultats du projet pour résoudre un problème sociétal", "Encouragement de nouvelles collaborations (p. ex, avec l’établissement d’enseignement, avec les personnes responsables de la supervision)", "Autre (si autre, veuillez préciser) :", "Selon l’option ou les options sélectionnée·s ci-dessus, veuillez décrire comment le·s bénéfice·s est/sont censé·s être réalisé·s dans le cadre de ce projet.",),
    "indigenous": ("2.9 Participation de la communauté autochtone ou impact sur celle-ci (le cas échéant) :", "Les projets qui impliquent les communautés autochtones ou ont un impact sur celles-ci doivent se conformer à la Politique sur la recherche autochtone.", "Veuillez fournir des renseignements sur :", "le soutien de la communauté autochtone pour le projet et son rôle dans l’établissement des objectifs et de l’approche;", "les plans concernant l’accès des communautés autochtones aux connaissances et aux données générées par le projet, ainsi que leur utilisation et leur gouvernance;", "l’expérience de l’équipe en recherche autochtone, y compris toute formation ou tout mentorat prévus pour la ou les personnes stagiaires pour remédier au manque d’expérience.", "Vous pouvez aussi soumettre une ou deux lettres de soutien d’un·e ou de deux Aîné·es autochtones, Gardien·nes du savoir ou des chercheur·es autochtones qui sont membres de la ou des communautés partenaires où les travaux se dérouleront et qui ont le pouvoir de parler des intérêts de la communauté.",),
    "relationship": ("2.10 Relations avec des projets Mitacs antérieurs ou en cours :", "Les personnes participantes (le ou la professeur·e superviseur·e ou l’organisation partenaire) ont-elles des projets Mitacs en cours ou à venir (soumis récemment, en même temps que cette demande ou prévue dans un avenir proche)?", "Dans l’affirmative, veuillez expliquer si la demande actuelle est liée à d’autres demandes et fournir des détails sur ce lien (p. ex, s’il n’y a aucun lien entre les demandes en raison de domaines de recherche différents, indiquez-le. Si elles sont liées, précisez comment elles se complètent, quelle sera la répartition des tâches, comment la communication et la supervision seront organisées, et quelles ressources seront partagées, etc.). Veuillez aussi fournir les numéros IT de projet, le cas échéant.", "Votre équipe de projet a-t-elle déjà soumis une demande à Mitacs dans le passé?", "Dans l’affirmative, veuillez indiquer si le projet actuel est lié à d’autres projets antérieurs et fournir des précisions sur ces liens, y compris les numéros IT du ou des projets concernés. Par exemple, s’il n’y a aucun lien entre les projets en raison de domaines de recherche différents, indiquez-le. S’ils sont liés, décrivez les réalisations des projets antérieurs et la manière dont la demande actuelle s'appuie sur les résultats précédents.",),
    "references": ("2.11 Références :", "Veuillez fournir la liste des références bibliographiques citées dans cette proposition.",),
  )} else {(
    "title": ("Accelerate Research Proposal",),
    "intern": ("1. Intern summary",),
    "workplan": ("1.A. Proposed workplan for internship unit(s) (IU):\n\nPlease state the name of each intern (enter ‘TBD’ if unknown), the intern’s academic level, and the number of internship units (IUs) associated with each intern. This table provides a high-level overview of the proposed research project and information about intern(s). Note that each IU corresponds to one 4 or 6-month internship. Please refer to the Accelerate Guide: Writing your proposal for assistance.",),
    "research": ("2. Description of proposed research",),
    "summary": ("2.1 Project summary:", "Please provide:", "an overview of the research problem", "a detailed description of the main activities of the partner organization and the challenge(s) the partner aims to solve through this project, and", "an outline of the anticipated social or economic benefits of the project for the partner organization(s).", "Please note that this section will be used to recruit reviewers. (Maximum 300 words)",),
    "context": ("2.2 Project context:", "Research problem or question: Clearly state the research problem or question your project is attempting to investigate, solve, and/or answer. (Maximum 50 words)", "Background and review of relevant prior work: Provide a literature review sufficient to contextualize the importance/significance of the research problem or question, incorporating relevant citations. References to academic literature must be cited in the text in a style typical to your field and compiled in the “References” section below. Reviewers should understand the state of the art and knowledge gaps in the research area that will be addressed through the objectives of the research project. (Minimum 500 words)",),
    "objectives": ("2.3 Overall project objectives:", "State the overall goal of the project.",),
    "timeline": ("2.4 Project sub-objectives & timeline:", "Based on the duration of your project (1 year or shorter, or longer than 1 year), please complete the appropriate table below and delete the other.",),
    "single-year": ("Project timeline for single-year projects (1 year or less):", "Provide a list of sub-objectives and respective tasks that you have planned to achieve the overall project objective(s).", "Indicate when each task will be performed and by which intern. State the name of each intern or enter the degree level and number in case unknown. For e.g., if you have two PhD students, label them as “PhD 1” and “PhD 2”)", "Mark the intended week(s) with an ‘x’ or highlight the appropriate boxes.", "Ensure there are no gaps in the timeline and that the effort required to complete each task matches the amount of time allocated for each intern.", "Ensure that there are tasks allocated to each intern.", "You may add or remove rows/columns from the table as necessary, depending on the number of sub-objectives, specific tasks and the duration of your project.",),
    "multi-year": ("Project timeline for multi-year projects (over 1 year):", "Provide a list of sub-objectives, broken down by month, that you have planned to achieve the overall project objective(s).", "Indicate when each task will be performed and by which intern. State the name of each intern or enter the degree level and number in case unknown. For e.g., if you have two PhD students, label them as “PhD 1” and “PhD 2”).", "Mark the intended month(s) with an ‘x’ or highlight the appropriate boxes.", "Ensure there are no gaps in the timeline and that the effort required to complete each task matches the amount of time allocated for each intern.", "Ensure that there are tasks allocated to each intern.", "You may add or remove rows/columns from the table as necessary, depending on the number of sub-objectives, specific tasks and the duration of your project.", "*Note that the same intern(s) could be involved in more than one sub-objective(s) and that more than one intern(s) could be involved in the same sub-objective(s).",),
    "method": ("2.5 Methodology/Approach:", "Describe the method(s) that will be used to achieve the project objectives, including technical details such as equipment, procedures, and/or study participants.", "Provide enough detail so that reviewers can determine if the proposed methodology is appropriate and sufficient to achieve the objectives/sub-objectives.",),
    "deliverables": ("2.6 Deliverables:", "Which of the following results do you expect the project to produce?", "Please select all that apply. At least one deliverable must be selected.", "Reports for the partner organization", "Presentations to the partner organization's staff", "Patent applications", "Conference presentations", "New research tools or methods", "Other intellectual property claims (copyrights, trademarks, industrial designs)", "Plans to commercialize a new technology", "New products or services", "Opportunities for the partner organization to hire new staff", "Expansion to new markets", "Publication in peer-reviewed journals, book chapters or technical publications", "Thesis chapter(s)", "Other (if other, please specify):",),
    "partner": ("2.7 Partner interaction:", "Please select only one option below to indicate the nature of the partner interaction:", "Describe:", "the activities the intern(s) will perform with the partner organization", "the individuals the intern(s) will interact directly with and how the partner organization’s staff will support and champion the project", "the resources (e.g., tools, data, facilities, etc.) provided to support the intern(s), and", "information about the partner’s physical premises (location) and/or virtual platform(s) where work will be conducted.", "If applicable, for Accelerate Entrepreneur applicants please (1) describe the activities that will be performed with the pre-approved incubator, including the expected interaction with incubator staff, and (2) indicate the resources the pre-approved incubator will provide, including information about space, resources, and expertise.", "Describe the nature of academic supervision during the internship period. Explain the type and frequency of interactions (e.g., meetings, phone calls, etc.) between the intern and academic supervisor.", "Describe how the project aligns with the interns(s) academic studies and supports their future career development. For example: expanding their professional network, gaining knowledge in a business or applied research context, developing skills in problem-solving, project management, creative thinking, communication, etc.",),
    "benefits": ("2.8 Benefit to the partner organization and to Canada:", "Explain how the project addresses the needs of the partner organization and benefits Canada. Please select all that apply. At least one option must be selected.", "Research and Development (R&D) to improve a product, process or market innovation", "Improved productivity for partner organization", "Contribution to the development of skilled talent in Canada", "Use of project results to address a societal challenge", "Fostering new collaborations (e.g. with the academic institution, academic supervisor)", "Other (if other, please specify):", "Based on the option(s) selected above, please describe how the benefit(s) is/are expected to be realized through this project.",),
    "indigenous": ("2.9 Indigenous community involvement or impact (if applicable):", "Internships that involve or impact Indigenous communities must comply with Mitacs’s Indigenous Research Policy.", "Please provide information on:", "Indigenous community support for the project, and their role in shaping its objectives & approach", "plans for Indigenous community access, use, and governance of resulting knowledge / data, and", "the team’s background in Indigenous research, including any planned training / mentorship the intern(s) will receive to address deficits in experience.", "You may also submit 1-2 letter(s) of support from Indigenous Elders, Knowledge Keepers, or Indigenous scholars who are members of the partner community / communities and possess the authority to speak on community interests.",),
    "relationship": ("2.10 Relationship with past/present Mitacs projects:", "Do any project participants (i.e. academic supervisor and/or partner organization) have other current or upcoming submissions to Mitacs (submitted recently, concurrently with this application, or planned for the near future)?", "If yes, please explain whether the current application is related to other submissions and provide details on how they are connected (e.g., if unrelated due to different research areas; or if related, how they complement each other, how the tasks will be distributed, how communication and supervision will be organized, and what resources will be shared, etc.). Please also share any relevant project IT#(s), if known.", "Has your project team submitted any applications to Mitacs in the past?", "If yes, please describe whether the current project is related to any past projects, and provide specifics about the relationship(s), including relevant project IT#(s). For example, explain if the projects are unrelated due to different research areas, or if related, outline the achievements of past projects and how the current application builds upon previous results.",),
    "references": ("2.11 References:", "Please provide a list of academic references cited in this proposal.",),
  )}
  let tr(en,fr-text)=if fr{fr-text}else{en}
  let names=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let rows(k)=get(k).split("\n").filter(x=>x!="").map(x=>x.split("|"))
  let selection(k)=get(k).split(",")
  let check(v)=if v{[☒]}else{[☐]}
  let section(label,body,level:2)={
    if level==1{
      show heading.where(level:1):it=>block(width:100%,above:14pt,below:10pt,sticky:true,align(center,it.body))
      heading(level:level,numbering:none,outlined:false,label)
    }else{heading(level:level,numbering:none,outlined:false,label)}
    body
  }
  let hint(s)=text(size:10pt,s)
  let bullets(arr)=if arr.len()>0{list(..arr.map(hint),tight:true)}
  let instruction(k,answer)={
    let vals=labels.at(k)
    section(vals.first(),{
      bullets(vals.slice(1))
      if has(answer){answer}
    })
  }
  let footer()=context align(right,text(size:9pt,[#tr("Page","Page") #counter(page).display("1") #tr("of","de") #counter(page).final().first()]))
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"us-letter",flipped:false,margin:1in,header:none,footer:footer(),footer-descent:14pt)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:if fr{"fr"}else{"en"},top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3pt,spacing:10pt,justify:false)
  set heading(numbering:none,outlined:false)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(fill:blue)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular")
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt,numbering:"1")
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.caption:set align(left)
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  align(center,text(font:latin-serif,weight:"bold",size:16pt,labels.title.first()))
  parbreak()
  section(labels.intern.first(),{
    let parts=labels.workplan.first().split("\n\n")
    text(size:12pt,weight:"bold",parts.first())
    parbreak()
    if parts.len()>1{hint(parts.at(1))}
    v(6pt)
    let interns=rows("interns")
    let cells=if interns.len()>0{
      interns.map(r=>(r.at(0,default:""),r.at(1,default:""),r.at(2,default:""),r.at(3,default:""))).flatten()
    }else{("","","","")}
    table(columns:(1.45fr,1fr,1fr,1.2fr),inset:6pt,stroke:.5pt,fill:(x,y)=>if y==0{rgb("#DDECF7")}else{none},
      table.header(
        strong(tr("Intern(s) name","Nom des stagiaires")),
        strong(tr("Academic level","Niveau académique")),
        strong(tr("Number of internship units","Nombre d’unités de stage")),
        strong(tr("Internship duration (months)","Durée du stage (mois)")),
      ),
      ..cells
    )
  },level:1)
  pagebreak(weak:true)
  section(labels.research.first(),{
    // No certification is asserted unless the applicant explicitly selects it.
    let confirmed=get("policy_confirmed")=="yes"
    [#check(confirmed) #hint(tr("I confirm that I have read Mitacs’ Policy on the Use of Artificial Intelligence in Proposal Development and Review.","Je confirme avoir lu la Politique de Mitacs sur l’utilisation de l’intelligence artificielle dans l’élaboration et l’évaluation des propositions."))]
  },level:1)
  instruction("summary",at("abstract"))
  instruction("context",at("background"))
  instruction("objectives",at("objectives"))
  section(labels.timeline.first(),hint(labels.timeline.last()))
  pagebreak(weak:true)
  set page(paper:"us-legal",flipped:true,margin:1in,header:none,footer:footer())
  {
    let timing=if months{labels.at("multi-year")}else{labels.at("single-year")}
    section(timing.first(),{
      bullets(timing.slice(1))
      let timeline=rows("timeline")
      let data=if timeline.len()>0{timeline}else{(("", "", ""),)}
      let all-nums=range(1,periods+1)
      // The period field accepts comma-separated numbers and ranges such as 1-6,9,11-15.
      let active(parts,n)=parts.any(x=>{
        let range-parts=x.split("-")
        if range-parts.len()==2 {
          let low=all-nums.position(i=>str(i)==range-parts.first())
          let high=all-nums.position(i=>str(i)==range-parts.last())
          low!=none and high!=none and n >= low+1 and n <= high+1
        }else{x==str(n)}
      })
      let year-head=if months{
        range(1,years+1).map(i=>table.cell(colspan:12,align:center,strong([#tr("Year","Année") #i])))
      }else{(table.cell(colspan:52,align:center,strong([#tr("Year","Année") 1])),)}
      let period-size=if months{6pt}else{7pt}
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      table(columns:(1.65in,1.15in,..range(periods).map(_=>1fr)),
        inset:(x:1pt,y:4pt),
        stroke:.4pt,
        align:(x,y)=>if x >= 2 or y==0{center+horizon}else{left+top},
        fill:(x,y)=>if y < 2{rgb("#DDECF7")}else{none},
        table.header(
          table.cell(rowspan:2,strong(tr("Sub-objectives / tasks","Sous-objectifs / tâches"))),
          table.cell(rowspan:2,strong(tr("Intern(s)","Stagiaires"))),
          ..year-head,
          ..all-nums.map(i=>text(size:period-size,str(if months{calc.rem(i - 1,12)+1}else{i}))),
        ),
        ..data.map(r=>{
          let parts=r.at(2,default:"").split(",")
          (r.at(0,default:""),r.at(1,default:""),..all-nums.map(i=>if active(parts,i){table.cell(fill:rgb("#C5DFF2"),text(size:period-size,[x]))}else{[]}))
        }).flatten(),
      )
      if has(at("timeline-notes")){at("timeline-notes")}
    })
  }
  pagebreak(weak:true)
  set page(paper:"us-letter",flipped:false,margin:1in,header:none,footer:footer())
  instruction("method",{
    if has(at("body")){at("body")}
    if has(at("appendix")){parbreak();at("appendix")}
  })
  let deliver=labels.deliverables
  section(deliver.first(),{
    for h in deliver.slice(1,3){hint(h);parbreak()}
    for (i,v) in deliver.slice(3).enumerate(){[#check(selection("deliverables").contains(str(i+1))) #hint(v)];linebreak()}
    if has(at("deliverables-extra")){at("deliverables-extra")}
  })
  let partner=labels.partner
  section(partner.first(),{
    hint(partner.at(1))
    parbreak()
    let mode=get("interaction",d:"unspecified")
    [#check(mode=="onsite") #tr("Onsite","Sur place")   #check(mode=="virtual") #tr("Virtual","Virtuelle")   #check(mode=="hybrid") #tr("Hybrid","Hybride")]
    bullets(partner.slice(2))
    if has(at("partner-interaction")){at("partner-interaction")}
  })
  let benefit=labels.benefits
  section(benefit.first(),{
    hint(benefit.at(1));parbreak()
    for (i,v) in benefit.slice(2,-1).enumerate(){[#check(selection("benefits").contains(str(i+1))) #hint(v)];linebreak()}
    parbreak();hint(benefit.last())
    if has(at("benefits-detail")){at("benefits-detail")}
  })
  instruction("indigenous",at("indigenous"))
  let rel=labels.relationship
  section(rel.first(),{
    let answer(k)={
      [#check(get(k)=="yes") #tr("Yes","Oui")   #check(get(k)=="no") #tr("No","Non")]
      parbreak()
    }
    hint(rel.at(1));parbreak()
    answer("current_project");hint(rel.at(2));parbreak()
    if has(at("current-project")){at("current-project")}
    hint(rel.at(3));parbreak()
    answer("past_project");hint(rel.at(4));parbreak()
    if has(at("past-project")){at("past-project")}
  })
  instruction("references",if has(at("bibliography")){render-bib(at("bibliography"),size:11pt,leading:3pt,entry-spacing:5pt)})
}
