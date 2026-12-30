#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  if correspondents.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{correspondents=(first,)}}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","preview","title-page")
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
    show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show table.cell:set text(weight:"regular")
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(weight:"bold",meta.title))}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if a.at("equal_contribution",default:false){super("a")}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", ")))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      if authors.any(a=>a.at("equal_contribution",default:false)){block([#super("a") These authors contributed equally to this work.])}
      for a in authors{
        if (("email","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<jast-art>])
      if inline{f}else if not source-only{notice(if f.kind==image{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n appears at the manuscript end.]})}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<jast-art>#if not source-only{notice([An unnumbered table appears at the manuscript end.])}])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<jast-art>]);if not source-only{notice([An unnumbered figure is supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jast-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("jast-table-note").update(0)
    {
      show strong:x=>x.body
      show footnote:f=>{
        counter("jast-table-note").step()
        context{
          let mark=numbering("a",counter("jast-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jast-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<jast-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    show table:set par.line(numbering:none)
    show figure:set par.line(numbering:none)
    let items=query(<jast-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode in ("main","preview"){pagebreak(weak:true)}
        let cap=if x.title!=none{[*#x.supplement #x.n.* #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if cap!=none{block(width:100%,if mode in ("main","preview"){[#x.supplement #x.n.]}else{cap})};align(center,x.body)
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<jast-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jast-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let declarations()={
    let records=(
      ([ORCID],if named{authors.filter(a=>has(a.at("orcid",default:""))).map(a=>[#a.name: #a.orcid]).join(parbreak())}else{[]}),
      ([Competing interests],if has(safe("competing-interests")){safe("competing-interests")}else if g("no_conflict",d:false){[No potential conflict of interest relevant to this article was reported.]}else{[]}),
      ([Funding sources],if has(safe("funding")){safe("funding")}else if g("no_funding",d:false){[This research was conducted without external financial support.]}else{[]}),
      ([Acknowledgments],if named{if has(s("acknowledgements")){s("acknowledgements")}else if g("no_acknowledgments",d:false){[Not applicable.]}}else{[]}),
      ([Availability of data and materials],safe("data-availability")),
      ([Author contributions],if named{s("author-contributions")}else{[]}),
      ([Ethics approval and consent to participate],(safe("ethics"),safe("consent")).filter(has).join(parbreak())),
      ([Declaration of generative AI],if has(safe("ai-declaration")){safe("ai-declaration")}else if g("no_ai",d:false){[No AI tools were used in this article.]}else{[]})
    )
    records
  }
  let body-content()={
    let c=s("body")
    let nodes=if has(c){c.at("children",default:(c,))}else{()}
    let method=nodes.position(h=>h.func()==heading and h.depth==1 and lower(h.body.at("text",default:"")) in ("methods","materials and methods","material and methods"))
    let method-note()=if has(safe("ethics")) or has(safe("consent")){
      heading(level:2,numbering:none)[Ethics approval and consent to participate]
      (safe("ethics"),safe("consent")).filter(has).join(parbreak())
    }
    if method==none{if has(c){c};method-note()}else{
      let end=range(method+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
      let cut=if end==none{nodes.len()}else{end}
      nodes.slice(0,cut).join();method-note();nodes.slice(cut).join()
    }
    s("tables");s("figures")
  }
  let form(rows)={
    set par.line(numbering:none)
    table(columns:(36%,64%),stroke:.5pt,inset:5pt,align:left+top,..rows.map(x=>(strong(x.first()),if has(x.last()){x.last()}else{[]})).flatten())
  }
  let detail(k)=if named{correspondents.filter(a=>has(a.at(k,default:""))).map(a=>[#a.name: #a.at(k)]).join(parbreak())}else{[]}
  let addresses()=if named{
    for (i,u) in affiliations.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors{if has(a.at("address",default:"")) or has(a.at("present_address",default:"")){block([#a.name:#if has(a.at("address",default:"")){[ #a.address]}#if has(a.at("present_address",default:"")){if has(a.at("address",default:"")){[; Present address: #a.present_address]}else{[ Present address: #a.present_address]}}])}}
  }
  let form-page()={
    align(center,text(weight:"bold")[JAST (Journal of Animal Science and Technology) TITLE PAGE])
    heading(numbering:none)[ARTICLE INFORMATION]
    form((
      ([Article type],g("article_type",d:"Research article")),
      ([Article title],meta.title),
      ([Running title],g("short_title")),
      ([Author],authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}]).join(", ")),
      ([Affiliation],addresses()),
      ..declarations()
    ))
    if named{
      heading(numbering:none)[CORRESPONDING AUTHOR CONTACT INFORMATION]
      form((
        ([Name],correspondents.map(a=>a.name).join(", ")),
        ([Email address],correspondents.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name: #a.email]).join(parbreak())),
        ([Secondary email address],g("secondary_email")),
        ([Address],(correspondents.map(a=>[#a.name: #units(a).join("; ")#if has(a.at("address",default:"")){[, #a.address]}]).join(parbreak()),s("contact-details")).filter(has).join(parbreak())),
        ([Cell phone number],g("cell_phone")),
        ([Office phone number],(detail("phone"),g("office_phone")).filter(has).join(parbreak())),
        ([Fax number],g("fax"))
      ))
    }
  }
  let has-si=has(s("appendix")) or has(s("supporting-information")) or has(s("supplementary"))
  let support(hidden:false)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if hidden{
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show figure:f=>pdf.artifact([])
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table,image):none
      show footnote:none
      pdf.artifact({s("appendix");s("supporting-information");s("supplementary")})
    }else{
      section("appendix",[Appendix])
      section("supporting-information",[Supporting material])
      section("supplementary",[Supplementary material])
    }
  }
  if mode=="title-page"{form-page();return}
  if mode=="cover-letter"{if named{title();title-details();s("cover-letter")};return}
  if mode=="supplement"{title();support();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none);show footnote.entry:none
    capture-art(body-content(),source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Additional figure legends])}
    return
  }
  if mode=="preview"{form-page();pagebreak(weak:true)}
  title()
  if mode!="preview"{title-details()}
  if has(g("short_title")){block([*Running title:* #g("short_title")])}
  if not (("abstract","body","bibliography","bib_manual","tables","figures","appendix","supporting-information","supplementary","figure-legends").any(k=>has(s(k)))) and not declarations().any(x=>has(x.last())){return}
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  capture-art(body-content())
  if mode=="main" and has-si{support(hidden:true)}
  for (i,(lab,txt)) in declarations().enumerate(){if has(txt) or i in (1,2,4,6,7) or (named and i in (0,5)){heading(numbering:none,lab);if has(txt){txt;parbreak()}}}
  if has-si{notice([Supporting material is supplied separately.])}
  refs()
  deferred(table)
  context{if query(<jast-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);deferred(image,legends:true);section("figure-legends",[Additional figure legends])}}
  if mode=="preview"{
    deferred(image)
    if has-si{pagebreak(weak:true);support()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
}
