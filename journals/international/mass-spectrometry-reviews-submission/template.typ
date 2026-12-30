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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..ns)=>numbering(("I.","A.","1.","a.","i.").at(calc.min(ns.pos().len(),5) - 1),ns.pos().last()))
  set enum(numbering:"a.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,outlined:false,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      let moved=authors.filter(a=>has(a.at("present_address",default:"")))
      let symbol(i)=("*","†","‡","§").at(calc.rem(i,4))* (calc.floor(i/4)+1)
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote(numbering:_=>symbol(moved.position(x=>x.name==a.name)))[Present address: #a.present_address]}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if (("email","orcid","address","phone").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
      if has(g("correspondence_address")){block([*Mailing address:* #g("correspondence_address")])}
      if has(g("telephone")){block([*Telephone:* #g("telephone")])}
      if has(g("running_title")){block([*Running title:* #g("running_title")])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label)=if has(safe(k)){heading(numbering:none,outlined:false,label);safe(k);parbreak()}
  let statements()={
    if named and (has(s("funding")) or has(s("acknowledgements"))){heading(numbering:none,outlined:false)[Acknowledgments];s("funding");parbreak();s("acknowledgements");parbreak()}
    heading(numbering:none,outlined:false)[Conflict of Interest]
    if has(safe("competing-interests")){safe("competing-interests");parbreak()}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.];parbreak()}
    heading(numbering:none,outlined:false)[Data Availability Statement]
    if has(safe("data-availability")){safe("data-availability");parbreak()}
    statement("ethics",[Ethical approval])
    statement("consent",[Patient consent])
    statement("permission",[Permission])
    if has(g("clinical_registration")){block([*Clinical trial registration:* #g("clinical_registration")])}
    if named{section("author-contributions",[Author contributions])}
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let contents()={
    front()
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=()
    let gr=(head:none,items:())
    for e in nodes{
      if e.func()==heading and e.depth==1{
        if gr.head!=none or gr.items.len()>0{groups.push(gr)}
        gr=(head:e,items:())
      }else{gr.items.push(e)}
    }
    if gr.head!=none or gr.items.len()>0{groups.push(gr)}
    let seen=false
    let is-method(h)=h!=none and lower(h.body.at("text",default:"")) in ("methods","materials and methods","methodology")
    let extra()={
      s("methods")
      if has(safe("ai-declaration")){heading(level:2)[AI use in methods];safe("ai-declaration");parbreak()}
    }
    for g in groups{
      if g.head!=none{g.head}
      g.items.join()
      if is-method(g.head) and not seen{extra();seen=true}
      parbreak()
    }
    if not seen and (has(s("methods")) or has(safe("ai-declaration"))){heading[Methods];extra()}
    s("tables")
    s("figures")
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<msr-art>])
      if not source-only{notice(if f.kind==image{[#f.supplement #n is supplied separately; its legend appears at the end.]}else{[#f.supplement #n appears at the end of the manuscript.]})}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<msr-art>]);if not source-only{notice([Table appears at the end of the manuscript.])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<msr-art>]);if not source-only{notice([Figure is supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<msr-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("msr-table-note").update(0)
    {
      show footnote:f=>{
        counter("msr-table-note").step()
        context{
          let mark=numbering("a",counter("msr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<msr-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<msr-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    let items=query(<msr-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none,outlined:false)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode=="main"{pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if x.n!=none and x.title!=none{
            set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
            oni-figure(x.body,kind:image,caption:x.title)
          }else{align(center,x.body)}
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<msr-inline-note>).any(m=>m.value==f.note.location()) and not query(<msr-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  let appendix()={
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none,outlined:false)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  if mode in ("figures","tables","captions"){set footnote.entry(separator:none);show footnote.entry:none;capture-art(contents(),source-only:true);deferred(if mode=="tables"{table}else{image},legends:mode=="captions");if mode=="captions"{section("figure-legends",[Additional figure legends])};return}
  if mode=="supplement"{title();supplement();return}
  if mode=="appendix"{title();appendix();return}
  if mode=="biography"{title();if named{section("biography",[Author biography]);s("author-photo")};return}
  if mode=="cover-letter"{title();if named{title-details();s("cover-letter")};return}
  if mode=="title-page"{title();if named{title-details()};statements();return}
  title()
  if named{title-details()}
  statements()
  if has(s("body")){
    pagebreak(weak:true)
    outline(title:[Table of Contents],depth:3)
    pagebreak(weak:true)
  }
  if mode=="main"{
    show footnote:f=>context{
      pdf.artifact([#metadata(f.location())<msr-inline-note>])
      [ (#f.body)]
    }
    capture-art(contents())
  }else{contents()}
  refs()
  if has(s("appendix")){if mode=="preview"{pagebreak(weak:true);appendix()}else{notice([Appendices are supplied separately.])}}
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if mode=="preview"{
    if has-si{pagebreak(weak:true);supplement()}
    if named{if has(s("biography")) or has(s("author-photo")){pagebreak(weak:true);section("biography",[Author biography]);s("author-photo")};if has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}}
  }else{
    if has-si{notice([Supporting information is supplied separately.])}
    if named and (has(s("biography")) or has(s("author-photo"))){notice([Author biographies and photographs are supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
  if mode=="main"{deferred(table);deferred(image,legends:true)}
  section("figure-legends",[Additional figure legends])
}
