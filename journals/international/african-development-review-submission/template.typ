#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let fr=meta.lang_code=="fr"
  let tr(en,francais)=if fr{francais}else{en}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:11.5pt,weight:"bold")
  show heading.where(level:4):set text(size:11.5pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular")
  show quote.where(block:false):set smartquote(quotes:(single:("“","”"),double:("‘","’")))
  show quote.where(block:false):set quote(quotes:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,strong([
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ])))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{
    if not query(<transformation-endnote>).any(m=>m.value.origin==e.note.location()){e}
  }
  let numbered-body(body)={
    show footnote:f=>{
      counter("transformation-endnote").step()
      context{
        let n=counter("transformation-endnote").get().first()
        [#super(str(n))#metadata((n:n,body:f.body,origin:f.location()))<transformation-endnote>]
      }
    }
    body
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let article-notes()=context{
    let rows=query(<transformation-endnote>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none,tr([Notes],[Notes]))
      for row in rows{block(width:100%,above:15.6pt,[#row.n. #row.body])}
      if present("notes"){s("notes")}
    }
  }
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,align(left,strong(meta.title)))}
  let authors()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=aff+("position","email","address","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (#tr([Corresponding author],[Auteur correspondant]))]}
        #if details.len()>0{[ — #details.join("; ")]}
      ])
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr([References],[Références]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Appendix],[Annexe]) #letter]}else{numbering("A.1",i+1,..n.pos().slice(1))})
        if cuts.len()==0{heading(numbering:none)[#tr([Appendix],[Annexe]) #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  title()
  authors()
  if g("document_part",d:"manuscript")=="title"{
    if named{section(tr("Author information","Informations sur les auteurs"),"author-note")}
  }else{
  counter("transformation-endnote").update(0)
  numbered-body({
    section(tr("Abstract","Résumé"),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong(tr([Keywords:],[Mots-clés :])) #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block(width:100%,above:6pt,[#strong(tr([JEL codes:],[Codes JEL :])) #g("jel_codes")])}
    s("body")
    s("figures")
    s("tables")
    appendix()
    section(tr("Supporting information","Informations complémentaires"),"supplement")
    if named{
      section(tr("Funding","Financement"),"funding")
      section(tr("Declaration of interests","Déclaration de conflits d’intérêts"),"conflicts")
      section(tr("Ethics statement","Déclaration éthique"),"ethics")
      section(tr("Data availability","Disponibilité des données"),"data-availability")
      section(tr("AI declaration","Déclaration relative à l’IA"),"ai-declaration")
      section(tr("Author information","Informations sur les auteurs"),"author-note")
      section(tr("Acknowledgements","Remerciements"),"acknowledgements")
    }else{section(tr("AI declaration","Déclaration relative à l’IA"),"ai-declaration-blind")}
  })
  article-notes()
  refs()
  }
}
