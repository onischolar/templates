#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let words=(
    en:(
      "abstract":"Abstract",
      "keywords":"Keywords",
      "refs":"References",
      "figures":"Figures (checking copy)",
      "tables":"Tables (checking copy)",
      "fund":"Funding",
      "ack":"Acknowledgements",
      "coi":"Disclosures",
      "appendix":"Appendix",
      "supp":"Supplementary material",
      "details":"Submission details",
      "presenter":"Submitting author:",
      "extra":"Additional draft material",
      "figure":"Figure",
      "table":"Table",
      "empty":"No abstract text has been entered. Use the complete draft to prepare the abstract.",
      "other":"Additional draft material is retained in the complete copy.",
      "note":"Prepare an author-written abstract for the online IAMCR submission system. The PDF is a checking copy. Verify the specific section call before submission; review limits vary.",
      "general":"General call: 800–1,000 words unless the selected section specifies otherwise.",
      "inc":"International Communication: 800–1,000 words, 3–5 keywords; English, French or Spanish.",
      "cpt":"Communication Policy and Technology: 500–800 words, including question, theory, methods, findings and policy relevance. Double-blind review; enable the anonymous switch to check the review copy.",
      "eth":"Ethics of Society and Ethics of Communication: 500–1,000 words including references; APA 7 preferred. English, French, Spanish or Portuguese.",
      "group":"Section / working group:",
      "study":"Student level:",
      "ai":"AI assistance disclosure (Ex Ordo, Step 7)",
      "ai-note":"Only supportive AI use, such as proofreading or translation, may be declared; intellectual content must be human-authored.",
    ),
    fr:(
      "abstract":"Résumé",
      "keywords":"Mots-clés",
      "refs":"Références",
      "figures":"Figures (version de vérification)",
      "tables":"Tableaux (version de vérification)",
      "fund":"Financement",
      "ack":"Remerciements",
      "coi":"Déclarations",
      "appendix":"Annexe",
      "supp":"Documents supplémentaires",
      "details":"Informations de soumission",
      "presenter":"Auteur déposant :",
      "extra":"Éléments supplémentaires",
      "figure":"Figure",
      "table":"Tableau",
      "empty":"Aucun résumé saisi. Préparez le résumé dans la version complète.",
      "other":"Les éléments supplémentaires figurent dans la version complète.",
      "note":"Préparez un résumé rédigé par les auteurs pour le système IAMCR en ligne. Ce PDF sert à la vérification. Consultez l’appel de la section choisie avant le dépôt.",
      "general":"Appel général : 800 à 1 000 mots, sauf indication contraire de la section.",
      "inc":"Communication internationale : 800 à 1 000 mots, 3 à 5 mots-clés ; anglais, français ou espagnol.",
      "cpt":"Politiques et technologies de communication : 500 à 800 mots, avec question, théorie, méthodes, résultats et pertinence politique. Activez l’anonymat pour vérifier la copie en double aveugle.",
      "eth":"Éthique de la société et de la communication : 500 à 1 000 mots, références comprises ; APA 7 de préférence. Anglais, français, espagnol ou portugais.",
      "group":"Section / groupe de travail :",
      "study":"Niveau d’études :",
      "ai":"Déclaration d’assistance par IA (Ex Ordo, étape 7)",
      "ai-note":"Seule l’assistance rédactionnelle, telle que la correction ou la traduction, peut être déclarée ; le contenu intellectuel doit être rédigé par les auteurs.",
    ),
    es:(
      "abstract":"Resumen",
      "keywords":"Palabras clave",
      "refs":"Referencias",
      "figures":"Figuras (copia de revisión)",
      "tables":"Tablas (copia de revisión)",
      "fund":"Financiación",
      "ack":"Agradecimientos",
      "coi":"Declaraciones",
      "appendix":"Apéndice",
      "supp":"Material suplementario",
      "details":"Datos de envío",
      "presenter":"Autor que realiza el envío:",
      "extra":"Material adicional",
      "figure":"Figura",
      "table":"Tabla",
      "empty":"No se ha introducido el resumen. Prepárelo en la versión completa.",
      "other":"El material adicional se conserva en la copia completa.",
      "note":"Prepare un resumen redactado por los autores para el sistema IAMCR en línea. Este PDF sirve para la revisión. Consulte la convocatoria de la sección elegida antes del envío.",
      "general":"Convocatoria general: 800–1000 palabras, salvo indicación de la sección elegida.",
      "inc":"Comunicación internacional: 800–1000 palabras, 3–5 palabras clave; inglés, francés o español.",
      "cpt":"Políticas y tecnologías de comunicación: 500–800 palabras, con pregunta, teoría, métodos, resultados y relevancia política. Active el anonimato para comprobar la revisión doble ciego.",
      "eth":"Ética de la sociedad y de la comunicación: 500–1000 palabras, referencias incluidas; se prefiere APA 7. Inglés, francés, español o portugués.",
      "group":"Sección / grupo de trabajo:",
      "study":"Nivel de estudios:",
      "ai":"Declaración de asistencia mediante IA (Ex Ordo, paso 7)",
      "ai-note":"Solo se permite declarar usos de apoyo, como la corrección o traducción; el contenido intelectual debe ser obra de los autores.",
    ),
    pt:(
      "abstract":"Resumo",
      "keywords":"Palavras-chave",
      "refs":"Referências",
      "figures":"Figuras (cópia de conferência)",
      "tables":"Tabelas (cópia de conferência)",
      "fund":"Financiamento",
      "ack":"Agradecimentos",
      "coi":"Declarações",
      "appendix":"Apêndice",
      "supp":"Material suplementar",
      "details":"Dados da submissão",
      "presenter":"Autor apresentador:",
      "extra":"Material adicional",
      "figure":"Figura",
      "table":"Tabela",
      "empty":"Nenhum resumo foi inserido. Prepare o resumo na versão completa.",
      "other":"Os demais materiais do manuscrito constam da versão completa.",
      "note":"Prepare um resumo redigido pelos autores para o sistema IAMCR online. Este PDF é uma cópia de conferência. Consulte a chamada da seção escolhida antes de submeter.",
      "general":"Chamada geral: 800–1000 palavras, salvo indicação contrária da seção escolhida.",
      "inc":"Comunicação internacional: 800–1000 palavras, 3–5 palavras-chave; inglês, francês ou espanhol.",
      "cpt":"Políticas e tecnologias de comunicação: 500–800 palavras, com pergunta, teoria, métodos, resultados e relevância política. Ative o anonimato para conferir o parecer duplo-cego.",
      "eth":"Ética da sociedade e da comunicação: 500–1000 palavras, incluindo referências; APA 7 preferencial. Inglês, francês, espanhol ou português.",
      "group":"Seção / grupo de trabalho:",
      "study":"Nível de formação:",
      "ai":"Declaração de assistência por IA (Ex Ordo, etapa 7)",
      "ai-note":"Apenas usos de apoio, como revisão linguística ou tradução, podem ser declarados; o conteúdo intelectual deve ser redigido pelos autores.",
    ),
  )
  let w=words.at(meta.lang_code,default:words.en)
  let t(k)=w.at(k)
  let portal=g("output",d:"complete")=="abstract"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:none)
  set par(leading:3.6pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if named and authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  notice(t("note"))
  let rule=g("section_rules",d:"general")
  notice(t(rule))
  if portal{
    if has(s("abstract")){
      heading(t("abstract"))
      s("abstract")
    }else if has(s("body")){
      heading(t("abstract"))
      s("body")
    }else{notice(t("empty"))}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(t("refs"))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
    if (
      (has(s("abstract")) and has(s("body"))) or has(s("appendix")) or has(s("supplementary"))
      or has(s("figures")) or has(s("tables"))
      or (named and (has(s("funding")) or has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
    ){notice(t("other"))}
  }else{
    section("abstract",t("abstract"))
    if has(s("body")){
      if has(s("abstract")){heading(t("extra"))}else{heading(t("abstract"))}
      s("body")
    }
    if has(s("figures")){heading(t("figures"));s("figures")}
    if has(s("tables")){heading(t("tables"));s("tables")}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(t("refs"))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
    if named{
      section("funding",t("fund"))
      section("acknowledgements",t("ack"))
    }
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading(t("coi"));disclosure;parbreak()}
    if has(s("appendix")){
      let material=s("appendix")
      let nodes=material.at("children",default:(material,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      counter(heading).update(0)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading(t("appendix"))}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    section("supplementary",t("supp"))
  }
  if (has(g("section_name")) or meta.keywords_list.len()>0
      or (named and (has(g("presenter")) or has(g("student_level"))))){
    heading(t("details"))
    field(t("group"),g("section_name"))
    if meta.keywords_list.len()>0{field(t("keywords")+":",meta.keywords_list.join("; "))}
    if named{
      field(t("presenter"),g("presenter"))
      field(t("study"),g("student_level"))
    }
  }
  if named and has(s("ai-disclosure")){
    heading(t("ai"))
    block(sticky:true,notice(t("ai-note")))
    s("ai-disclosure")
  }
}
