#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"bold")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:none,inset:4pt,align:left+top)
  let section(k,title)=if has(s(k)){heading(numbering:none,outlined:false,title);s(k);parbreak()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let title()={
    if has(meta.title){block(width:100%,meta.title)}
    if has(g("short_title")){block([Running title: #g("short_title")])}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliation=authors.map(units).flatten().dedup()
  let title-page()={
    title()
    if named{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliation.position(x=>x==u)+1)).join(","))}]).join(", "))
      for (i,u) in affiliation.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
        if has(a.at("email",default:"")){block([#a.name: #link("mailto:"+a.email,a.email)])}
        if has(a.at("present_address",default:"")){block([Present address — #a.name: #a.present_address])}
      }
      if has(g("social_handles")){block([Social media: #g("social_handles")])}
      if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();s("funding")}
      heading(numbering:none)[Conflict of interest declaration]
      if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflict of interest.]}
      section("author-contributions",[Author contributions])
    }
  }
  let front()={section("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}}
  let lower-title(h)=if h==none{""}else{lower(h.body.at("text",default:""))}
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=()
    let gr=(head:none,items:())
    for e in nodes{
      if e.func()==heading and e.depth==1{
        if gr.head!=none or gr.items.len()>0{groups.push(gr)}
        gr=(head:e,items:())
      }else{gr.items.push(e)}
    }
    if gr.head!=none or gr.items.len()>0{groups.push(gr)}
    let methods=false
    let concludes=false
    let ethics()={
      if has(safe("ethics")){heading(level:2,numbering:none)[Ethics];safe("ethics");parbreak()}
      if has(safe("consent")){heading(level:2,numbering:none)[Consent];safe("consent");parbreak()}
    }
    for item in groups{
      let t=lower-title(item.head)
      if not methods and t in ("results","discussion","conclusions","conclusion") and (has(safe("ethics")) or has(safe("consent"))){heading[Materials and Methods];ethics();methods=true}
      if item.head!=none{item.head}
      item.items.join()
      if not methods and t in ("methods","materials and methods","material and methods","methodology"){ethics();methods=true}
      if not concludes and t in ("conclusion","conclusions"){s("conclusions");concludes=true}
      parbreak()
    }
    if not methods and (has(safe("ethics")) or has(safe("consent"))){heading[Materials and Methods];ethics()}
    if not concludes{section("conclusions",[Conclusions])}
    s("tables")
    s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<bos-art>])
      if not source-only{notice([#f.supplement #n is supplied separately.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<bos-art>]);if not source-only{notice([Table is supplied separately.])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<bos-art>]);if not source-only{notice([Figure is supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bos-hidden-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k)=context{
    let items=query(<bos-art>).map(m=>m.value).filter(x=>x.kind==k)
    for (i,x) in items.enumerate(){
      if i>0 or mode=="complete"{pagebreak(weak:true)}
      let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,cap)}
        x.body
      }else{
        if x.n!=none and x.title!=none{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
      }
      if x.note!=none{x.note}
      if x.translated!=none{x.translated}
      if x.footnotes!=none{x.footnotes}
    }
  }
  show footnote.entry:f=>context if not query(<bos-hidden-footnote>).any(m=>m.value==f.note.location()){f}
  let appendix()={
    if not has(s("appendix")){return}
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];idx=1;counter(heading).update(1)}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        e
      }
    }
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();section("supplement",[Supporting information]);appendix();return}
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    capture({front();body()},source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{section("figure-legends",[Additional figure legends])}
    return
  }
  title-page()
  if named{pagebreak(weak:true);title()}
  front()
  capture(body())
  refs()
  if mode=="complete"{
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    deferred(table)
    deferred(image)
    section("figure-legends",[Additional figure legends])
    if has(s("supplement")){pagebreak(weak:true);section("supplement",[Supporting information])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has(s("appendix")) or has(s("supplement")){notice([Appendices and supporting information are supplied separately.])}
    if has(s("figure-legends")){notice([Additional figure legends are supplied with the figure files.])}
    if named and has(s("cover-letter")){notice([The signed authors’ statement is supplied separately.])}
  }
}
