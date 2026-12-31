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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Times New Roman",)+latin-serif,size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#if c.kind==image{[Fig.]}else{c.supplement}#if n!=none{[ #n.] }]) #c.body])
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
          let mark=numbering("a",n+1)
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
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Figure]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,text(font:("Times New Roman",)+latin-serif,size:14pt,weight:"bold",t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    let mark(a)=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
    if authors.len()>0{align(center,authors.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))}
    for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{
      if a.at("corresponding",default:false){block([*Corresponding author:* #a.name])}else if has(a.at("email",default:"")){block(a.name)}
      for v in (a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")){if has(v){block(v)}}
    }
    if has(s("equal-contribution")){block([Equal contribution#footnote(s("equal-contribution"))])}
    section("contact-details",[Correspondence]);section("present-address",[Present address details]);section("author-note",[Author note])
    section("author-appointments",[Qualifications and current appointments]);section("source-of-work",[Source of work])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{section("acknowledgements",[Acknowledgements])}
    if has(s(safe("conflicts"))) or named and g("conflict_status")=="none"{heading(numbering:none)[Conflict of Interest Statement];if has(s(safe("conflicts"))){s(safe("conflicts"))}else{[None declared.]}}
    if named{if has(s("funding")){section("funding",[Funding])}else if g("funding_status")=="none"{heading(numbering:none)[Funding];[None declared.]};section("author-contributions",[Author Contributions])}
    section(safe("data-availability"),[Data availability]);section(safe("ai-declaration"),[Declaration of generative AI and AI-assisted technologies in the writing process])
  }
  let abstract()={
    let rows=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    if has(s("abstract")) or rows.any(v=>has(s(v.first()))){heading(numbering:none)[Abstract];s("abstract");for (k,l) in rows{if has(s(k)){block([*#l:* #s(k)])}}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    if has(s("abbreviations")){block([Abbreviations#footnote(s("abbreviations"))])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}else{s("bib_manual")}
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
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let method-body()={
    set heading(numbering:"1.1")
    let body=s("body")
    let values=((safe("ethics"),[Ethical approval]),(safe("consent"),[Informed consent])).filter(x=>has(s(x.first())))
    if values.len()>0{
      let parts=body.at("children",default:(body,))
      let at=parts.position(h=>h.func()==heading and h.depth==1 and h.body in ([Method],[Methods],[Materials and methods],[Materials and Methods]))
      let end=if at==none{parts.len()}else{range(at+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).depth==1)}
      let stop=if end==none{parts.len()}else{end}
      parts.slice(0,stop).join()
      for (k,caption) in values{heading(level:if at==none{1}else{2},numbering:none,caption);s(k)}
      parts.slice(stop).join()
    }else{body}
  }
  let main-content()={method-body();s("figures");s("tables")}
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<jts-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,if f.kind==table{if n!=none{[\[INSERT TABLE #n HERE\]]}else{[Table follows the references.]}}else{[#f.supplement#if n!=none{[ #n]} supplied separately.]}))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>capture-one(f)
    if tables or source-only{
      show table:t=>{
        if tables{pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jts-art>])}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table follows the references.]))}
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
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          v(6pt,weak:true)
          table-body(x.body,general:x.note)
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{{set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:x.alt);oni-figure(x.body,kind:image,caption:x.caption)}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if x.translated!=none{block(x.translated)}
      if kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  let titles()={title();if has(g("subtitle")){title(t:g("subtitle"))}}
  let title-page()={titles();if named{if has(g("short_title")){block([Running title: #g("short_title")])};if has(g("word_count")){block([Word count: #g("word_count")])};ident()}}
  if mode=="title"{title-page()}
  else if mode=="cover"{title(t:[Cover letter]);titles();if named{ident();s("cover-letter");section("copyright-transfer",[Copyright transfer and author declaration])}}
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{title(t:[Graphical abstract]);s("graphical-abstract")}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<jts-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jts-source-note>).any(m=>m.value==e.note.location()){e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("figures");s("tables")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplementary material]);titles();s("supplement");section("supplementary-caption",[Supplementary captions])}
  else{
    if named and authors.len()>0{title-page();pagebreak(weak:true)}
    titles();abstract()
    main-content();declarations();refs();section("figure-legends",[Additional figure legends]);section("media-captions",[Media captions]);appendix()
    if mode=="complete"{section("highlights",[Highlights]);section("graphical-abstract",[Graphical abstract]);section("supplement",[Supplementary material]);section("supplementary-caption",[Supplementary captions]);if named{section("cover-letter",[Cover letter]);section("copyright-transfer",[Copyright transfer and author declaration])}}
    else{
      if has(s("highlights")){block([Highlights are supplied separately.])}
      if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
      if has(s("supplement")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    }
  }
}
