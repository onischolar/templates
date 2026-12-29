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
      "figures":"Figures",
      "tables":"Tables",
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
      "track":"Track:",
      "panel":"Panel:",
      "note":"Notes remain in the full paper; leave bibliographical notes out of the submitted abstract.",
      "full-body":"The remaining manuscript is in the full paper.",
      "ipsa-note":"Paper proposal: title up to 25 words; abstract up to 350 words, covering the research question and methodological approach. Do not include references, bibliographical notes or contact details in the submitted abstract.",
      "ipsa-ref":"References are not part of the submitted proposal abstract; citation markers are for checking only. See the full paper for sources.",
      "ipsa-long":"The full paper exceeds the 25-page limit. Revise it before submission. The draft retains all material.",
    ),
    fr:(
      "abstract":"Résumé",
      "keywords":"Mots-clés",
      "refs":"Références",
      "refs-check":"Références (version de vérification)",
      "figures":"Figures",
      "tables":"Tableaux",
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
      "track":"Thème :",
      "panel":"Panel :",
      "note":"Les notes restent dans le texte intégral ; ne mettez pas de notes bibliographiques dans le résumé soumis.",
      "full-body":"Le reste du manuscrit figure dans le texte intégral.",
      "ipsa-note":"Proposition : titre de 25 mots maximum ; résumé de 350 mots maximum, précisant la question et la méthode de recherche. Ne pas inclure de références, de notes bibliographiques ni de coordonnées dans le résumé soumis.",
      "ipsa-ref":"Les références ne font pas partie du résumé soumis ; les citations ne servent ici qu’à la vérification. Les sources figurent dans le texte intégral.",
      "ipsa-long":"Le texte intégral dépasse la limite de 25 pages. Révisez-le avant la soumission ; tous les éléments sont conservés.",
    ),
    it:(
      "abstract":"Riassunto",
      "keywords":"Parole chiave",
      "refs":"Riferimenti bibliografici",
      "refs-check":"Riferimenti bibliografici (copia di verifica)",
      "figures":"Figure",
      "tables":"Tabelle",
      "fund":"Finanziamenti",
      "ack":"Ringraziamenti",
      "coi":"Dichiarazioni",
      "appendix":"Appendice",
      "supp":"Materiale supplementare",
      "details":"Dati per la presentazione",
      "presenter":"Autore responsabile:",
      "extra":"Materiale aggiuntivo",
      "figure":"Figura",
      "table":"Tabella",
      "empty":"Non è stato inserito alcun riassunto. Prepararlo nella versione completa.",
      "other":"Il materiale aggiuntivo è conservato nella versione completa.",
      "art":"Le illustrazioni fuori dal testo del riassunto sono disponibili nella versione completa.",
      "bib":"Le fonti citate sono conservate nella versione completa.",
      "track":"Area tematica:",
      "panel":"Panel:",
      "note":"Le note restano nell’articolo completo; non includere note bibliografiche nel riassunto inviato.",
      "full-body":"Il resto del manoscritto è disponibile nell’articolo completo.",
      "ipsa-note":"Proposta: titolo di massimo 25 parole; riassunto di massimo 350 parole, con domanda di ricerca e approccio metodologico. Non includere riferimenti, note bibliografiche o recapiti nel riassunto inviato.",
      "ipsa-ref":"I riferimenti non fanno parte del riassunto inviato; le citazioni qui servono solo alla verifica. Le fonti sono nell’articolo completo.",
      "ipsa-long":"L’articolo supera il limite di 25 pagine. Rivederlo prima dell’invio; tutti i contenuti sono conservati.",
    ),
  )
  let w=words.at(meta.lang_code,default:words.en)
  let t(k)=w.at(k)
  let portal=g("output",d:"full")=="proposal"
  set document(title:meta.title,author:if portal{()}else{authors.map(a=>a.name)},keywords:meta.keywords_list)
  set page(paper:g("paper_size",d:"a4"),margin:1in,numbering:if portal{none}else{"1"},number-align:center+bottom)
  set par(leading:1.8pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if portal
  show footnote.entry:f=>if portal{none}else{f}
  show footnote:f=>if portal{context{
    counter(footnote).update(n=>calc.max(0,n - 1))
    h(2pt)
    text(style:"italic",[(#t("note"))])
    h(2pt)
  }}else{f}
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
  if portal{
    notice(t("ipsa-note"))
    if has(s("abstract")){
      heading(t("abstract"))
      {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let parts=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
        block(width:100%,above:5pt,below:5pt,align(left,[#f.supplement #n — #t("art")]))
      }
      show table:b=>pdf.artifact(notice(t("art")))
        s("abstract")
      }
    }else{notice(t("empty"))}
    if has(s("body")){notice(t("full-body"))}
    if has(s("figures")) or has(s("tables")){notice(t("art"))}
    if has(s("bibliography")) or has(s("bib_manual")){notice(t("ipsa-ref"))}
    if (
      has(s("appendix")) or has(s("supplementary"))
      or (named and (has(s("funding")) or has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
    ){
      notice(t("other"))
    }
    if meta.keywords_list.len()>0{field(t("keywords")+":",meta.keywords_list.join("; "))}
    if has(g("track")){field(t("track"),g("track"))}
    if has(g("panel")){field(t("panel"),g("panel"))}
  }else{
    field(t("track"),g("track"))
    field(t("panel"),g("panel"))
    if named{field(t("presenter"),g("presenter"))}
    section("abstract",t("abstract"))
    if meta.keywords_list.len()>0{field(t("keywords")+":",meta.keywords_list.join("; "))}
    s("body")
    if has(s("figures")){heading(t("figures"));s("figures")}
    if has(s("tables")){heading(t("tables"));s("tables")}
    if named{
      section("funding",t("fund"))
      section("acknowledgements",t("ack"))
    }
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading(t("coi"));disclosure;parbreak()}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(t("refs"))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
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
    context{
      if counter(page).get().first()>25{notice(t("ipsa-long"))}
    }
  }
}
