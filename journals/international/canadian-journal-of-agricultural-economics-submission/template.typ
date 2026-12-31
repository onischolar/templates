#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let final=g("stage",d:"initial")=="accepted"
  let fr=meta.lang_code=="fr"
  let tr(en,fr-value)=if fr{fr-value}else{en}
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover-letter")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:it=>block(width:100%,above:18pt,below:12pt,sticky:true,[#if it.numbering!=none{[#context counter(heading).display(it.numbering) | ]}#if it.numbering==none{it.body}else if it.level==1{upper(it.body)}else{it.body}])
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set footnote.entry(separator:line(length:30%,stroke:.5pt))
  set footnote(numbering:"1")
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let notes-counter=counter("jaae-endnote")
  show footnote.entry:e=>context{
    if not query(<jaae-note>).any(m=>m.value.origin==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()){e}
  }
  let notes()=context{
    let rows=query(<jaae-note>).map(x=>x.value)
    if rows.len()>0 or present("notes"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Notes],[Notes]))
      for r in rows{block(width:100%,[#metadata(none)#label("jaae-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })

  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(text(size:16pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none,tr([References],[Références]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","phone","telephone","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){tr([ (Corresponding author)],[ (Auteur correspondant)])}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
    if present("contact-details"){block([#strong(tr([Contact details:],[Coordonnées :])) #s("contact-details")])}
    if present("present-address"){block([#strong(tr([Present address:],[Adresse actuelle :])) #s("present-address")])}
  }
  let abstract()={
    if present("abstract"){heading(numbering:none,tr([Abstract],[Résumé]));s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong(tr([Keywords:],[Mots-clés :])) #meta.keywords_list.join(", ")])}
    if present("abstract-translation"){
      set text(lang:if fr{"en"}else{"fr"})
      heading(numbering:none,tr([Résumé],[Abstract]))
      s("abstract-translation")
      if has(g("translated_keywords")){block([#strong(tr([Mots-clés :],[Keywords:])) #g("translated_keywords")])}
    }
  }
  let title-declarations()=if named{
    section(tr("Acknowledgements","Remerciements"),"acknowledgements")
    section(tr("Funding","Financement"),"funding")
    section(tr("Competing interests","Conflits d’intérêts"),"conflicts")
    section(tr("Author contributions","Contributions des auteurs"),"author-contributions")
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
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
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading(level:1,numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption-title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let explicit=f.at("alt",default:none)
        let descriptions=actual-alt(original,caption-title)+(if has(explicit) and explicit not in ("Table","Figure",number-text(caption-title)){(explicit,)}else{()})
        let seq=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,seq:seq,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[#tr([Insert Table],[Insérer le tableau]) #n #tr([here],[ici])\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[#tr([Figure],[Figure]) #n #tr([is supplied separately],[est fournie séparément]). #if has(caption-title){caption-title}\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,seq:0,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[\[INSERT TABLE HERE\]])}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, first-sheet:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      pagebreak(weak:true)
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#if kind==image{r.supplement}else{tr([Table],[Tableau])} #r.n. #if r.title!=none{r.title}])}
      if kind==table{if has(caption){table-body(align(left,caption))};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))

        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }

  let main-text()={s("body");s("figures");s("tables");appendix()}
  if mode=="figures"{
    capture(main-text(),source-only:true,tables:false,images:true)
    deferred(image,artwork:true)
    section(tr([Figure captions],[Légendes des figures]),"figure-legends")
  }else if mode=="title"{
    title()
    identity()
    title-declarations()
  }else if mode=="cover-letter"{
    title(t:tr([Cover letter],[Lettre de présentation]));if named{s("cover-letter")}
  }else if mode=="supplement"{
    title(t:tr([Supplementary material],[Documents supplémentaires]))
    if present("supplement"){s("supplement");refs()}
  }else{
    if final and has(g("running_title")){block(width:100%,align(right,g("running_title")))}
    title()
    if named{
      identity()
      if mode=="complete"{title-declarations();pagebreak(weak:true);title()}
      else if ("acknowledgements","conflicts","funding","author-contributions").any(present){notice(tr([Author declarations are supplied on the separate title page.],[Les déclarations des auteurs figurent sur la page de titre distincte.]))}
    }
    abstract()
    if final{capture(main-text(),tables:true,images:true)}else{main-text()}
    section(tr("Ethics approval","Approbation éthique"),if named{"ethics"}else{"ethics-blind"})
    section(tr("Data availability","Disponibilité des données"),if named{"data-availability"}else{"data-availability-blind"})
    section(tr("AI declaration","Déclaration d’IA"),if named{"ai-declaration"}else{"ai-declaration-blind"})
    notes()
    refs()
    if final{deferred(table,artwork:true,first-sheet:true);if mode=="complete"{deferred(image,artwork:true)}}
    section(tr("Figure captions","Légendes des figures"),"figure-legends")
    if mode=="complete"{section(tr("Supplementary material","Documents supplémentaires"),"supplement");if named{section(tr("Cover letter","Lettre de présentation"),"cover-letter")}}
    else if present("supplement"){notice(tr([Supplementary material is supplied separately.],[Les documents supplémentaires sont fournis séparément.]))}
    if mode=="manuscript" and named and present("cover-letter"){notice(tr([The cover letter is supplied separately.],[La lettre de présentation est fournie séparément.]))}
  }
}
