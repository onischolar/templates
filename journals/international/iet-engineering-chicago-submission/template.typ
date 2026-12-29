#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"initial")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ],"")
  let part(k,h,required:false)=if has(k) or required{
    heading(numbering:none,outlined:false,h)
    if has(k){s(k);parbreak()}
  }
  let name(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(x)=x.at("affiliation_list",default:()).map(name).filter(v=>v!="").dedup()
  let aff=a.map(units).flatten().dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if x.at("note",default:"")!=""{footnote(numbering:"a",x.note)}#if x.at("present_address",default:"")!=""{footnote(numbering:"a",[Present address: #x.present_address])}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in a{
        if x.at("email",default:"")!=""{block(width:100%,[#x.name: #x.email])}
        if x.at("orcid",default:"")!=""{block(width:100%,[ORCID: #x.orcid])}
      }
    }
    if meta.at("running_title",default:"")!=""{[Running title: #meta.running_title];parbreak()}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<prism-art>])
      if not source-only{block(width:100%,if f.kind==table{[Place Table #n near here.]}else{[Place Figure #n near here.]})}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Insert unnumbered table here.])}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Figure artwork is supplied separately.])}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()){e}}
  let deferred(k,legends:false)=context{
    let items=query(<prism-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none,if k==table{[Table captions]}else{[Figure captions]})}
    for x in items{
      if not legends{pagebreak(weak:true)}
      let cap=if x.title!=none or x.n!=none{block(width:100%,sticky:k==table,below:5pt,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{
        cap
        if not legends{
          set footnote(numbering:"a")
          counter(footnote).update(0)
          x.body
        }
      }else{if not legends{align(center,x.body)};cap}
      if x.translated!=none{x.translated}
      if x.note!=none{x.note}
      x.footnotes
    }
  }


  let inline-art(content)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:[]))<prism-art>])
      }
      f
    }
    content
  }
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let declarations()={
    if not meta.is_blind{
      part("acknowledgements","Acknowledgments")
      part("funding","Funding",required:true)
    }
    part(safe("data-availability"),"Data availability",required:true)
    part(safe("competing-interests"),"Conflict of interest",required:true)
    part(safe("ethics-statement"),"Ethics approval")
    part(safe("consent"),"Patient consent")
    part(safe("permission"),"Permission to reproduce material")
    part(safe("trial-registration"),"Clinical trial registration")
  }
  let front()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join("; ")];parbreak()}
    s("body")
    s("figures");s("tables")
  }
  let appendix()=if has("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"A1")
    set math.equation(numbering:"(A1)")
    s("appendix")
  }
  let toc()={
    block(text(weight:"bold",meta.title))
    if a.len()>0{block(a.map(x=>[#x.name#if x.at("corresponding",default:false){super("*")}]).join(", "))}
    s("graphical-toc-summary")
    {show figure:f=>f.body;align(center,block(width:60mm,height:50mm,align(center+horizon,s("graphical-abstract"))))}
  }
  if mode=="title-page"{title();declarations()}
  else if mode=="graphical-toc"{toc()}
  else if mode=="correspondence"{title();if not meta.is_blind{s("correspondence-details")}}
  else if mode=="supplement"{title();part("supplementary","Supplementary material");appendix();bib()}
  else if mode in ("figures","tables"){
    capture(front(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{part("figure-legends","Figure legends")}
  }else{
    title();declarations()
    if mode=="revision"{
      capture(front())
      bib();deferred(image,legends:true);part("figure-legends","Figure legends")
      if has("appendix") or has("supplementary"){[Appendices and supplementary material are supplied separately.];parbreak()}
      if has("graphical-abstract") or has("graphical-toc-summary"){[Graphical TOC is supplied separately.];parbreak()}
      if has("correspondence-details") and not meta.is_blind{[Corresponding author details supplied separately.]}
    }else{
      inline-art(front());bib();deferred(image,legends:true);part("figure-legends","Figure legends")
      if mode=="complete"{
        appendix();part("supplementary","Supplementary material")
        if has("graphical-abstract") or has("graphical-toc-summary"){pagebreak(weak:true);toc()}
        if not meta.is_blind{part("correspondence-details","Corresponding author details")}
      }else{
        if has("appendix") or has("supplementary"){[Appendices and supplementary material are supplied separately.]}
        if has("graphical-abstract") or has("graphical-toc-summary"){[Graphical TOC is supplied separately.]}
        if has("correspondence-details") and not meta.is_blind{[Corresponding author details supplied separately.]}
      }
    }
  }
}
