#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let es=meta.lang_code=="es"
  let l(en,sp)=if es{sp}else{en}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<jts-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jts-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("jts-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("jts-table-symbol").step()
        context{
          let n=counter("jts-table-symbol").get().first()-1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<jts-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<jts-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{l([Table],[Tabla])}else{l([Figure],[Figura])} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,strong(t))}
  let titles()={title(t:if has(g("title_en")){g("title_en")}else if not es{meta.title});title(t:if has(g("title_es")){g("title_es")}else if es{meta.title})}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    let mark(a)=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
    if authors.len()>0{block(authors.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([#l("Present address","Dirección actual"): #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))}
    for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{
      if has(a.at("email",default:"")) or a.at("corresponding",default:false){block([#a.name#if a.at("corresponding",default:false){[ (#l("Corresponding author","Autor para correspondencia"))]}#if has(a.at("email",default:"")){[: #a.email]}])}
      for k in ("address","orcid"){if has(a.at(k,default:"")){block(a.at(k))}}
    }
    if has(g("twitter")){block([X: #g("twitter")])}
    if has(g("word_count")){block([#l("Word count","Número de palabras"): #g("word_count")])}
    section("contact-details",l([Correspondence],[Correspondencia]))
    section("present-address",l([Present address details],[Dirección actual]))
    section("author-note",l([Author note],[Nota del autor]))
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let title-statements()=if named{
    section("funding",l([Funding],[Financiación]))
    if has(s("conflicts")) or g("conflict_status")=="none"{heading(numbering:none,l([Conflicts of interest],[Conflictos de intereses]));if has(s("conflicts")){s("conflicts")}else{l([The authors declare no conflicts of interest.],[Los autores declaran no tener conflictos de intereses.])}}
    section("acknowledgements",l([Acknowledgments],[Agradecimientos]))
    section("author-contributions",l([Author contributions],[Contribución de los autores]))
  }
  let abstracts()={
    let generic=("abstract-background","abstract-methods","abstract-results","abstract-conclusion")
    for lang in ("en","es"){
      let labels=if lang=="es"{("Introducción y objetivos","Métodos","Resultados","Conclusiones")}else{("Introduction and objectives","Methods","Results","Conclusions")}
      let keys=("introduction","methods","results","conclusions").map(k=>"abstract-"+lang+"-"+k)
      let native=(lang=="es")==es
      if has(s("abstract-"+lang)) or keys.any(k=>has(s(k))) or native and (has(s("abstract")) or generic.any(k=>has(s(k)))){
        heading(numbering:none,if lang=="es"{[Resumen]}else{[Abstract]})
        if native and has(s("abstract")){s("abstract")};s("abstract-"+lang)
        for i in range(4){
          let vals=if native{(s(generic.at(i)),s(keys.at(i))).filter(has)}else{(s(keys.at(i)),).filter(has)}
          if vals.len()>0{block([*#labels.at(i):* #vals.join([ ])])}
        }
        if has(g("trial_registration")){block([#if lang=="es"{[Registro del ensayo clínico]}else{[Trial registration]}: #g("trial_registration")])}
      }
      let kw=if has(g("keywords_"+lang)){g("keywords_"+lang)}else if native{meta.keywords_list.join("; ")}
      if has(kw){block([*#if lang=="es"{[Palabras clave]}else{[Keywords]}:* #kw])}
    }
    section("abbreviations",l([Abbreviations (English and Spanish)],[Abreviaturas (inglés y español)]))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,l([References],[Bibliografía]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:l([Appendix],[Apéndice]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([#l("Appendix","Apéndice") #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading(l([Appendix],[Apéndice]))}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let central()={
    state("rec-central",false).update(true)
    s("central-illustration")
    state("rec-central",false).update(false)
  }
  let main-content()={s("body");s("figures");s("tables");central()}
  let declarations()={
    section(safe("ethics"),l([Ethical considerations],[Consideraciones éticas]))
    section(safe("consent"),l([Informed consent],[Consentimiento informado]))
    section(safe("data-availability"),l([Data availability],[Disponibilidad de datos]))
    section("key-points-known",l([What is known about the topic?],[¿Qué se sabe del tema?]))
    section("key-points-added",l([What does this study add?],[¿Qué aporta de nuevo?]))
    section(safe("ai-declaration"),l([Statement on the use of artificial intelligence],[Declaración sobre el uso de inteligencia artificial]))
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},central:state("rec-central",false).get(),footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<jts-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,if f.kind==table{if n!=none{l([\[INSERT TABLE #n HERE\]],[\[INSERTAR TABLA #n AQUÍ\]])}else{l([Table follows the references.],[La tabla aparece después de la bibliografía.])}}else{[#f.supplement#if n!=none{[ #n]} #l("supplied separately.","se presenta por separado.")]}))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture-one(f)
    if tables or source-only{
      show table:t=>{
        if tables{pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,central:false,footnotes:none,alt:none))<jts-art>])}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,l([Table follows the references.],[La tabla aparece después de la bibliografía.])))}
      }
      if source-only{
        show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set math.equation(alt:"Equation")
        show math.equation:e=>pdf.artifact([])
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<jts-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<jts-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none,l([Figure legends],[Pies de figura]))}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          v(6pt,weak:true)
          table-body(x.body,general:x.note)
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{{set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:l([Figure],[Figura]),alt:x.alt);oni-figure(x.body,kind:image,caption:if x.central{[#l("Central illustration","Ilustración central"). #if has(x.caption){x.caption} #if has(s("central-illustration-caption")){s("central-illustration-caption")}]}else{x.caption})}}
      }else if kind==image and (x.caption!=none or x.central){art-caption(image,x.n,if x.central{[#l("Central illustration","Ilustración central"). #if has(x.caption){x.caption} #if has(s("central-illustration-caption")){s("central-illustration-caption")}]}else{x.caption})}
      if x.translated!=none{block(x.translated)}
      if kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{if not items.any(x=>x.central){section("central-illustration-caption",l([Central illustration caption],[Leyenda de la ilustración central]))};section("figure-legends",l([Additional figure legends],[Pies de figura adicionales]))}
  }
  let title-page()={titles();ident();title-statements()}
  if mode=="title"{title-page()}
  else if mode=="cover"{title(t:l([Cover letter],[Carta de presentación]));titles();if named{ident();s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<jts-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jts-source-note>).any(m=>m.value==e.note.location()){e}
    if mode!="legends"{title(t:if mode=="tables"{l([Tables],[Tablas])}else{l([Figures],[Figuras])})}
    collect(main-content(),images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:l([Supplementary material],[Material suplementario]));titles();s("supplement");section("supplementary-caption",l([Supplementary captions],[Pies del material suplementario]))}
  else{
    if named and authors.len()>0{title-page();pagebreak(weak:true)}
    titles();abstracts()
    if mode=="complete"{main-content()}else{collect(main-content(),tables:true,move:true,tail:true)}
    declarations();refs()
    if mode!="complete"{pagebreak(weak:true);art(table,display:true);art(image)}
    else{section("central-illustration-caption",l([Central illustration caption],[Leyenda de la ilustración central]));section("figure-legends",l([Additional figure legends],[Pies de figura adicionales]))}
    if mode=="complete"{appendix();section("supplement",l([Supplementary material],[Material suplementario]));section("supplementary-caption",l([Supplementary captions],[Pies del material suplementario]));if named{section("cover-letter",l([Cover letter],[Carta de presentación]))}}
    else{appendix();if has(s("supplement")) or has(s("supplementary-caption")){block(l([Supplementary material is supplied separately.],[El material suplementario se presenta por separado.]))}}
  }
}
