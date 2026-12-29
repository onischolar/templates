#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let initial=mode=="main"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let alt-line(body,title)={
    let values=image-alt(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
    block(width:100%,above:4pt,[*Alt text:* #if values.len()==0{[Please describe the figure for readers who cannot see it.]}else{values.join("; ")}])
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  show footnote.entry:f=>context {
    if not query(<nsr-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<nsr-hidden-note>).any(m=>m.value==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("nsr-table-note").update(0)
    {
      show footnote:f=>{
        counter("nsr-table-note").step()
        context{
          let mark=numbering("a",counter("nsr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<nsr-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<nsr-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{
      oni-figure-layout((..p,note:none,footnotes:none))
      alt-line(p.body,p.title)
      if p.note!=none{block(p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let pair(label,value)=if has(value){block(width:100%,[*#label:* #value])}
  let field(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let people()=if named{
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#a.name#if has(a.at("name_zh",default:"")){[ (#a.name_zh)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{if a.at("corresponding",default:false){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Address],a.at("address",default:""))
        pair([Telephone],a.at("phone",default:""))
        pair([Fax],a.at("fax",default:""))
      }}
    }
    pair([Correspondence],g("correspondence"))
    pair([Telephone],g("telephone"))
    pair([Fax],g("fax"))
    if has(s("contact-details")){s("contact-details")}
    if has(s("author-note")){s("author-note")}
  }
  let title-page()={title();people()}
  let cover()={
    heading[Cover letter]
    title-page()
    if named{
      field("cover-letter",[Significance and special requirements])
      field("prior-submission",[Previous NSR submissions and revisions])
      field("related-manuscripts",[Related manuscripts under consideration])
    }
  }
  let body-content()={
    field("introduction",[Introduction])
    let material=s("body")
    let nodes=if has(material){material.at("children",default:(material,))}else{()}
    let i=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Materials and Methods],[Materials and methods],[MATERIALS AND METHODS]))
    let end=if i!=none{nodes.slice(i+1).position(x=>x.func()==heading and x.at("depth",default:1)==1)}
    let stop=if i==none{none}else if end==none{nodes.len()}else{i+1+end}
    if i==none{nodes.join()}else{nodes.slice(0,i).join();nodes.slice(stop).join()}
    field("results",[Results])
    field("discussion",[Discussion])
    field("conclusion",[Conclusion])
    if i!=none{nodes.slice(i,stop).join()}
    if has(s("methods")) or has(s("experimental-methods")){
      if i==none{heading[Materials and Methods]}
      s("methods");s("experimental-methods")
    }
    s("tables");s("figures")
  }
  let conf=s(if named{"competing-interests"}else{"competing-interests-blind"})
  let disclosure()={
    field("summary-points",[Summary Points])
    field("future-issues",[Future Issues])
    if named{field("acknowledgements",[Acknowledgements]);field("funding",[Funding]);field("author-contributions",[Author contributions])}
    field(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    if has(conf){heading[Conflict of interest statement];conf}
    else if g("conflict_status")=="none"{block(width:100%,[*Conflict of interest statement.* None declared.])}
    else if has(s("body")){block(width:100%,[Conflict of interest statement: Please provide this required declaration before submission.])}
    field(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI disclosure])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt,hanging-indent:15pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<nsr-art>])
      if not source-only{
        block(width:100%,above:6pt,below:6pt,[\[INSERT #if f.kind==table{[TABLE]}else{[FIGURE]} #n HERE\]])
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<nsr-art>
      #if not source-only{block(width:100%,[INSERT UNNUMBERED TABLE HERE])}
    ])
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<nsr-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<nsr-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:6pt,sticky:kind==table,[*#p.supplement #p.n.* #if p.title!=none{p.title}])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        counter("nsr-replay-note").update(0)
        context {
          {show footnote:f=>{
            counter("nsr-replay-note").step()
            context {
              let mark=numbering("a",counter("nsr-replay-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<nsr-table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<nsr-table-note>).filter(m=>m.value.at("table",default:-1)==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
        alt-line(p.body,p.title)
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let supplementary()={
    heading[Supplementary data]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:16pt,below:8pt,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))
      }
      let tag(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
      set figure(numbering:tag)
      set math.equation(numbering:n=>[(#tag(n))])
      s("appendix")
    }
  }
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplementary"{
    show link:it=>if repr(it.dest).starts-with("<oni-ref-"){it.body}else{it}
    title();supplementary();refs();return
  }
  if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    replay(if mode=="tables"{table}else{image},legends:mode=="legends")
    capture(body-content(),source-only:true)
    if mode=="legends"{field("figure-legends",[Additional figure legends])}
    return
  }
  title-page()
  if has(s("abstract")) or has(s("body")) or ("introduction","results","discussion","conclusion","methods").any(k=>has(s(k))){
    pagebreak(weak:true)
  }
  field("abstract",[Abstract])
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  if mode=="final"{capture(body-content())}else{body-content()}
  disclosure()
  refs()
  field("abbreviations",[Abbreviations and Definitions])
  field("reference-annotations",[Annotation of References])
  field("related-resources",[List of related resources])
  if mode=="final"{context if query(<nsr-art>).any(m=>m.value.kind==image){heading[Figure legends];replay(image,legends:true)}}
  field("figure-legends",[Additional figure legends])
  if mode=="final"{context if query(<nsr-art>).any(m=>m.value.kind==table){block(width:100%,[Tables are supplied in the separate Tables export.])}}
  if mode=="complete"{
    if has(s("supplementary")) or has(s("appendix")){pagebreak(weak:true);supplementary()}
    if named and (has(s("cover-letter")) or has(s("prior-submission")) or has(s("related-manuscripts"))){pagebreak(weak:true);cover()}
    field("teaser-text",[Teaser text])
  }else{
    if has(s("appendix")) or has(s("supplementary")){block(width:100%,[Appendices and supporting data are supplied separately in the Supplementary data export.])}
    if named and (has(s("cover-letter")) or has(s("prior-submission")) or has(s("related-manuscripts"))){block(width:100%,[The cover letter is supplied separately.])}
    if has(s("teaser-text")){block(width:100%,[Teaser text is supplied after acceptance; see the complete proof.])}
  }
}
