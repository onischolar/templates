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
  set page(paper:"a4",margin:(x:3cm,y:5cm),numbering:"1",number-align:top+right)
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
  set table(inset:(x:4pt,y:7.8pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<cjp-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<cjp-hidden-note>).any(m=>m.value==e.note.location()){e}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let table-body(body)=context{
    let owner=here()
    let c=counter("cjp-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{let n=c.get().first()-1
          let mark=numbering("a",n+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<cjp-table-note>#super(mark)]
        }
      }
      body
    }
    context for n in query(<cjp-table-note>).map(e=>e.value).filter(x=>x.owner==owner){
      block(width:100%,above:lead,[#super(n.mark) #n.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions;v(6pt,weak:true);table-body(p.body)
    if p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,v)=if has(v){block(width:100%,[*#label* #v])}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let category=(research:[Original Research],trial:[Clinical Trial],review:[Systematic or Scoping Review]).at(kind)
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,k) in (([Postal address:],"address"),([Email:],"email"),([Phone:],"phone"),([ORCID:],"orcid"),([Author note:],"note")){
        field(lab,a.at(k,default:""))
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
      if mode=="title"{field([Present address:],a.at("present_address",default:""))}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    field([Word count:],g("word_count"))
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let abstract()={
    let pairs=(("abstract-objective",[Objective:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusions:]))
    if has(s("abstract")) or pairs.any(x=>has(s(x.first()))) or has(s(safe("trial-registration"))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
      field([Trial registration:],s(safe("trial-registration")))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let methods-disclosures()={
    if has(s(safe("ethics"))){field([Ethics approval:],s(safe("ethics")))}
    if kind=="trial" and has(s(safe("trial-registration"))){field([Trial registration:],s(safe("trial-registration")))}
  }
  let declarations()={
    if named{section("acknowledgements",[Acknowledgments]);section("author-contributions",[Author contributions])}
    heading(numbering:none)[Statements and Declarations]
    let entries=(
      ("ethics",[Ethical considerations],"ethics_not_required",[Ethical approval was not required.]),
      ("consent",[Consent to participate],"participation_na",[Not applicable]),
      ("consent-publication",[Consent for publication],"publication_na",[Not applicable]),
      ("conflicts",[Declaration of conflicting interest],"no_conflict",[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]),
      ("funding",[Funding statement],"no_funding",[The author(s) received no financial support for the research, authorship, and/or publication of this article.]),
      ("data-availability",[Data availability],"data_na",[Not applicable])
    )
    for (k,label,flag,neg) in entries{
      heading(level:2,numbering:none,label)
      if has(s(safe(k))){s(safe(k))}
      else if g(flag,d:false){neg}
      parbreak()
    }
    section(safe("ai-declaration"),[AI use disclosure])
  }
  let title-page()={title();block(category);ident();declarations()}
  let present-addresses()=if named and mode!="title"{
    let current=authors.filter(a=>has(a.at("present_address",default:"")))
    if current.len()>0{
      heading(numbering:none)[Present addresses]
      for a in current{block([#a.name: #a.present_address])}
    }
  }
  let plain-language()={
    heading(numbering:none)[Plain language title]
    s("plain-language-title")
    heading(numbering:none)[Plain language summary]
    s("plain-language-summary")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let render-doc(doc,new-pages:false)=if has(doc){
    for e in doc.at("children",default:(doc,)){
      if new-pages and e.func()==heading and e.depth==1{pagebreak(weak:true)}
      e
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
  let body(disclose:true)={
    let found=false
    if has(s("body")){
      let doc=oni-run-in-headings(s("body"),levels:(4,5))
      for e in doc.at("children",default:(doc,)){
        e
        if disclose and not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){
          methods-disclosures();found=true
        }
      }
    }
    if disclose and not found{methods-disclosures()}
    render-doc(s("tables"));render-doc(s("figures"))
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect-tables(doc)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cjp-deferred-table>])
      if n!=none{block([Table #n follows on a separate page.])}
    }
    show table:t=>pdf.artifact([#metadata((n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cjp-deferred-table>])
    doc
  }
  let separate-tables()=context{
    for m in query(<cjp-deferred-table>){
      let x=m.value
      pagebreak(weak:true)
      if x.n!=none{block(sticky:true,[*Table #x.n:* #if x.title!=none{x.title}])}
      if x.translated!=none{block(sticky:true,x.translated)}
      table-body(x.body)
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let capture(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(v.body).filter(has)
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<cjp-art>])
      if not only{
        block(width:100%,align(center,if n==none{[Figure supplied separately.]}else{[Figure #n supplied separately.]}))
      }
    }
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cjp-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let figures(artwork:true)=context{
    let rows=query(<cjp-art>).map(m=>m.value)
    if not artwork and rows.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in rows.enumerate(){
      if artwork{
        if i>0{pagebreak(weak:true)}
        {set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:if has(x.alt){x.alt}else{none});oni-figure(x.body,kind:image,caption:x.title)}
      }else{block(width:100%,[#if x.n!=none{strong([Figure #x.n. ])}#if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    section("figure-legends",[Additional figure legends])
  }
  if mode=="title"{title-page()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="plain-language"{title();plain-language()}
  else if mode=="supplement"{title(t:[Supplemental material]);title();s("supplement");refs()}
  else if mode=="figures"{title(t:[Figures]);capture({body(disclose:false);appendix()},only:true);figures()}
  else{
    title()
    if named{ident()}
    abstract()
    if mode=="main" and g("artwork_layout",d:"inline")=="separate"{collect-tables(capture(body()))}else{collect-tables(body())}
    declarations();present-addresses()
    refs()
    if mode=="main" and g("artwork_layout",d:"inline")=="separate"{collect-tables(capture(appendix()));figures(artwork:false)}
    else{section("figure-legends",[Additional figure legends]);collect-tables(appendix())}
    separate-tables()
    if mode=="complete"{
      if has(s("supplement")){pagebreak(weak:true);section("supplement",[Supplemental material])}
      if has(s("plain-language-title")) or has(s("plain-language-summary")){pagebreak(weak:true);plain-language()}
      if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    }else{
      if has(s("supplement")){block([Supplemental material is supplied separately.])}
      if has(s("plain-language-title")) or has(s("plain-language-summary")){block([Plain language title and summary accompany the submission form.])}
    }
  }
}
