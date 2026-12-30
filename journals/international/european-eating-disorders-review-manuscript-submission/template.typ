#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:lead+4pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(left)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<eedr-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<eedr-hidden-note>).any(m=>m.value==e.note.location()){e}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let table-body(body)=context{
    let owner=here()
    let c=counter("eedr-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{let n=c.get().first()-1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<eedr-table-note>#super(mark)]
        }
      }
      body
    }
    context for n in query(<eedr-table-note>).map(e=>e.value).filter(x=>x.owner==owner){
      block(width:100%,above:3pt,[#super(n.mark) #n.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions;v(6pt,weak:true);table-body(p.body)
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,v)=if has(v){block(width:100%,[*#label* #v])}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let category=(research:[Research article],review:[Review article],brief:[Brief report]).at(kind)
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,k) in (([Present address:],"present_address"),([Postal address:],"address"),([Email:],"email"),([Phone:],"phone"),([ORCID:],"orcid"),([Author note:],"note")){
        field(lab,a.at(k,default:""))
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    field([Word count:],g("word_count"))
  }
  let declarations()={
    let pairs=(("data-availability",[Data availability statement]),("funding",[Funding statement]),("conflicts",[Conflict of interest disclosure]),("ethics",[Ethics approval statement]),("consent",[Patient consent statement]),("permission",[Permission to reproduce material]),("trial-registration",[Clinical trial registration]),("ai-declaration",[AI use disclosure]))
    for (k,l) in pairs{
      let safe=if named{k}else{k+"-blind"}
      if named or has(s(safe)){
        if has(s(safe)){section(safe,l)}
        else if named and k=="conflicts" and g("no_conflict",d:false){heading(numbering:none,l);[The authors declare no conflicts of interest.];parbreak()}
        else if named and k=="funding" and g("no_funding",d:false){heading(numbering:none,l);[The authors received no funding.];parbreak()}
      }
    }
    if named{section("author-contributions",[Author contributions])}
  }
  let title-page()={title();block(category);ident();declarations()}
  let abstract()={
    let pairs=(("abstract-objective",[Objective:]),("abstract-methods",[Method:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusions:]))
    if has(s("abstract")) or pairs.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
    }
    if has(s("highlights")){heading(numbering:none)[Highlights];s("highlights");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let render-doc(doc,new-pages:false)=if has(doc){
    for e in doc.at("children",default:(doc,)){
      if new-pages and e.func()==heading and e.depth==1{pagebreak(weak:true)}
      if e.func()==table{table-body(e)}else{e}
    }
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {set figure(numbering:n=>letter+"."+str(n));set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
       set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
       if cuts.len()==0{heading[Appendix]}
       render-doc(oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5)))}
    }
  }
  let hidden-appendix()={
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect,figure,table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<eedr-hidden-note>])}
    set heading(bookmarked:false,outlined:false)
    pdf.artifact(appendix())
  }
  let body(new-pages:true)={
    if has(s("body")){
      let doc=oni-run-in-headings(s("body"),levels:(4,5))
      render-doc(doc,new-pages:new-pages and kind=="research")
    }
    render-doc(s("tables"));render-doc(s("figures"))
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(v.body).filter(has)
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<eedr-art>])
      if not only{
        block(width:100%,align(center,if n==none{[Figure supplied separately.]}else{[Figure #n supplied separately.]}))
        if v.title!=none{block([*Figure #n.* #v.title])}
        if v.translated!=none{block(v.translated)}
        if v.note!=none{block(v.note)}
        if v.footnotes!=none{v.footnotes}
      }
    }
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eedr-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let figures()=context{
    for (i,x) in query(<eedr-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      {set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:if has(x.alt){x.alt}else{none});oni-figure(x.body,kind:image,caption:x.title)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    section("figure-legends",[Additional figure legends])
  }
  let toc()={
    title(t:[Graphical table of contents entry]);title()
    if named and authors.len()>0{block(align(center,authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    if has(s("toc-text")){s("toc-text");parbreak()}
    if has(s("toc-graphic")){
      show figure:f=>f.body
      align(center,block(width:50mm,height:60mm,{
        show image:i=>context{let size=measure(i);let factor=calc.min(1,50mm/calc.max(size.width,1pt),60mm/calc.max(size.height,1pt));scale(x:factor*100%,y:factor*100%,reflow:true,i)}
        s("toc-graphic")
      }))
    }
  }
  if mode=="title"{title-page()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="toc"{toc()}
  else if mode=="appendix"{title();appendix()}
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");refs()}
  else if mode=="figures"{title(t:[Figures]);capture(body(new-pages:false),only:true);figures()}
  else{
    if named{title-page();pagebreak(weak:true)}else{title()}
    abstract()
    if has(s("body")) or has(s("tables")) or has(s("figures")){
      if kind=="research"{pagebreak(weak:true)}
      if mode=="main" and g("artwork_layout",d:"inline")=="separate"{capture(body())}else{body()}
    }
    if not named{declarations()}
    if named and has(s("acknowledgements")){if kind=="research"{pagebreak(weak:true)};section("acknowledgements",[Acknowledgments])}
    refs()
    section("figure-legends",[Additional figure legends])
    if mode=="complete"{
      appendix()
      if has(s("supplement")){pagebreak(weak:true);section("supplement",[Supporting information])}
      if has(s("toc-text")) or has(s("toc-graphic")){pagebreak(weak:true);toc()}
      if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")){hidden-appendix();block([Appendices are supplied separately.])}
      if has(s("supplement")){block([Supporting information is supplied separately.])}
      if has(s("toc-text")) or has(s("toc-graphic")){block([The graphical table of contents entry accompanies the submission separately.])}
    }
  }
}
