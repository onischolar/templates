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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if (("email","orcid","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}#if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<yjbm-art>])
      if inline{f}else if not source-only{notice(if f.kind==image{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n appears at the manuscript end.]})}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<yjbm-art>#if not source-only{notice([An unnumbered table appears at the manuscript end.])}])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<yjbm-art>]);if not source-only{notice([An unnumbered figure is supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<yjbm-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("yjbm-table-note").update(0)
    {
      show footnote:f=>{
        counter("yjbm-table-note").step()
        context{
          let mark=numbering("a",counter("yjbm-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<yjbm-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<yjbm-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    let items=query(<yjbm-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n. #x.title*]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode in ("main","preview"){pagebreak(weak:true)}
        let cap=if x.title!=none{[*#x.supplement #x.n. #x.title*]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if cap!=none{block(width:100%,cap)};align(center,x.body)
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<yjbm-endnote>).any(m=>m.value.loc==f.note.location()) and not query(<yjbm-hidden-note>).any(m=>m.value==f.note.location()) and not query(<yjbm-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let body-notes(content)={
    counter("yjbm-note").update(0)
    show footnote:f=>{
      counter("yjbm-note").step()
      context{let mark=str(counter("yjbm-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body,loc:f.location()))<yjbm-endnote>]}
    }
    content
  }
  let endnotes()=context{
    let entries=query(<yjbm-endnote>)
    if entries.len()>0{pagebreak(weak:true);heading(numbering:none)[Footnotes];for x in entries{block(width:100%,[#super(x.value.mark) #x.value.body])}}
  }
  let front()={
    set par(leading:1.8pt,spacing:2pt)
    show heading:set block(above:5pt,below:2pt)
    title()
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    if has(g("submission_date")){block([*Date:* #g("submission_date")])}
    title-details()
    if named{
      if has(s("contact-details")){section("contact-details",[Correspondence])}
      if has(g("fax")){block([*Fax:* #g("fax")])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    section("abbreviations",[Abbreviations])
    for (k,lab) in (("word_count",[Word count]),("figure_count",[Figures]),("table_count",[Tables]),("reference_count",[References])){
      if has(g(k)){block([*#lab:* #g(k)])}
    }
    if named{section("acknowledgements",[Acknowledgments]);section("author-contributions",[Author contributions]);section("funding",[Funding])}
    if has(safe("ai-declaration")){block([*AI disclosure:* #safe("ai-declaration")])}
  }
  let body-content()={
    let pieces=s("body")
    let nodes=if has(pieces){pieces.at("children",default:(pieces,))}else{()}
    let split=nodes.position(h=>h.func()==heading and h.depth==1 and lower(h.body.at("text",default:"")) in ("methods","materials and methods","material and methods","case presentation"))
    let ethics()={
      if has(safe("ethics")){heading(level:2,numbering:none)[Ethical approval];safe("ethics")}
      if has(safe("consent")){heading(level:2,numbering:none)[Consent];safe("consent")}
      if has(safe("data-availability")){heading(level:2,numbering:none)[Data availability];safe("data-availability")}
    }
    if split==none{if has(pieces){pieces};ethics()}else{
      let end=range(split+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
      let cut=if end==none{nodes.len()}else{end}
      nodes.slice(0,cut).join();ethics();nodes.slice(cut).join()
    }
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);section("appendix",[Appendix])}
    s("tables");s("figures")
  }
  let cover()={
    if named{title();title-details();section("cover-letter",[Cover letter]);if has(s("competing-interests")){section("competing-interests",[Conflicts of interest])}}
  }
  if mode=="cover-letter"{cover();return}
  if mode=="title-page"{front();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    capture-art(body-content(),source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Additional figure legends])}
    return
  }
  if mode=="supplement"{title();section("supporting-information",[Supporting material]);section("supplementary",[Supplementary material]);return}
  front()
  if not (("abstract","body","bibliography","bib_manual","appendix","tables","figures","figure-legends","supporting-information","supplementary").any(k=>has(s(k)))){return}
  pagebreak(weak:true)
  heading(numbering:none)[Abstract]
  s("abstract")
  pagebreak(weak:true)
  capture-art(body-notes(body-content()))
  if named{section("competing-interests",[Conflicts of interest])}
  if not named and has(safe("competing-interests")){heading(numbering:none)[Conflicts of interest];safe("competing-interests")}
  endnotes()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  context{if query(<yjbm-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);deferred(image,legends:true);section("figure-legends",[Additional figure legends])}}
  deferred(table)
  if mode=="preview"{
    deferred(image)
    if has(s("supporting-information")) or has(s("supplementary")){pagebreak(weak:true);section("supporting-information",[Supporting material]);section("supplementary",[Supplementary material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }else{
    if has(s("supporting-information")) or has(s("supplementary")){notice([Supporting material is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
