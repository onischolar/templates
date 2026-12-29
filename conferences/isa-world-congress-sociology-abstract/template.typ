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
      "refs-check":"References (checking copy)",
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
      "art":"See the complete copy for the artwork outside the abstract text.",
      "bib":"The referenced sources remain in the complete copy.",
      "session":"Session:",
      "group":"Research committee / group:",
      "isa-note":"ISA online abstract: maximum 300 words and seven authors. Select one session and use a language accepted by that session. The PDF is a checking copy for the online submission.",
    ),
    fr:(
      "abstract":"Résumé",
      "keywords":"Mots-clés",
      "refs":"Références",
      "refs-check":"Références (version de vérification)",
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
      "art":"Consultez la version complète pour les illustrations hors du texte du résumé.",
      "bib":"Les sources citées figurent dans la version complète.",
      "session":"Session :",
      "group":"Comité ou groupe de recherche :",
      "isa-note":"Résumé ISA à saisir en ligne : 300 mots et sept auteurs maximum. Choisissez une session et une langue acceptée par celle-ci. Ce PDF est une version de vérification.",
    ),
    es:(
      "abstract":"Resumen",
      "keywords":"Palabras clave",
      "refs":"Referencias",
      "refs-check":"Referencias (copia de revisión)",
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
      "art":"Consulte la copia completa para ver las ilustraciones fuera del texto del resumen.",
      "bib":"Las fuentes citadas se conservan en la copia completa.",
      "session":"Sesión:",
      "group":"Comité o grupo de investigación:",
      "isa-note":"Resumen ISA para el sistema en línea: máximo 300 palabras y siete autores. Seleccione una sesión y un idioma admitido por ella. Este PDF es una copia de revisión.",
    ),
  )
  let w=words.at(meta.lang_code,default:words.en)
  let t(k)=w.at(k)
  let portal=g("output",d:"complete")=="abstract"
  set document(title:meta.title,author:if portal{()}else{authors.map(a=>a.name)},keywords:meta.keywords_list)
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
  if named and not portal and authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  notice(t("isa-note"))
  if portal{
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let parts=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
        block(width:100%,above:5pt,below:5pt,align(left,[#f.supplement #n — #t("art")]))
      }
      show table:b=>pdf.artifact(notice(t("art")))
      if has(s("abstract")){
        heading(t("abstract"))
        s("abstract")
      }else if has(s("body")){
        heading(t("abstract"))
        s("body")
      }else{notice(t("empty"))}
    }
    if has(s("figures")) or has(s("tables")){notice(t("art"))}
    if has(s("bibliography")) or has(s("bib_manual")){notice(t("bib"))}
    if (
      (has(s("abstract")) and has(s("body"))) or has(s("appendix")) or has(s("supplementary"))
      or (named and (has(s("funding")) or has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
    ){
      notice(t("other"))
    }
  }else{
    section("abstract",t("abstract"))
    if has(s("body")){
      if has(s("abstract")){heading(t("extra"))}else{heading(t("abstract"))}
      s("body")
    }
    if has(s("figures")){heading(t("figures"));s("figures")}
    if has(s("tables")){heading(t("tables"));s("tables")}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(t("refs-check"))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0pt)}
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
  if has(g("session")) or has(g("group")) or (named and not portal and has(g("presenter"))) or meta.keywords_list.len()>0{
    heading(t("details"))
    field(t("session"),g("session"))
    field(t("group"),g("group"))
    if named and not portal{field(t("presenter"),g("presenter"))}
    if meta.keywords_list.len()>0{field(t("keywords")+":",meta.keywords_list.join("; "))}
  }
}
