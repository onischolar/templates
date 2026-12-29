#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let revac=meta.at("journal",default:"ntrev")=="revac"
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
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if meta.at("line_numbers",default:true) and mode in ("main","revision","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in a.filter(x=>x.at("corresponding",default:false)){
        if x.at("email",default:"")!=""{block(width:100%,[Corresponding author: #x.name, #x.email])}
      }
    }
    if meta.at("running_title",default:"")!=""{[Running title: #meta.running_title];parbreak()}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<prism-art>])
      if not source-only{block(width:100%,if f.kind==table{[Insert Table #n here.]}else{[Figure #n artwork is supplied separately.]})}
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
    if legends and items.len()>0{heading(numbering:none)[Figure captions]}
    for x in items{
      if not legends{pagebreak(weak:true)}
      let cap=if x.title!=none or x.n!=none{block(width:100%,sticky:k==table,below:5pt,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{cap;x.body}else{if not legends{align(center,x.body)};cap}
      if x.translated!=none{x.translated}
      if x.note!=none{x.note}
      x.footnotes
    }
  }

  let front()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join(", ")];parbreak()}
  }
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let ethics()={
    part(safe("research-ethics"),"Ethical approval")
    part(safe("informed-consent"),"Informed consent")
  }
  let body-content()={
    if not revac or not (has(safe("research-ethics")) or has(safe("informed-consent"))){s("body");return}
    let nodes=s("body").fields().at("children",default:(s("body"),))
    let method-head(n)=n.func()==heading and n.depth==1 and lower(n.body.at("text",default:"")) in ("methods","materials and methods","methodology","material and methods")
    let explicit=nodes.any(method-head)
    let methods=false
    let emitted=false
    for n in nodes{
      if n.func()==heading and n.depth==1{
        if methods and not emitted{ethics();emitted=true;methods=false}
        if not explicit and not emitted and lower(n.body.at("text",default:"")) in ("results","results and discussion","discussion","conclusion","conclusions"){heading[Methods];ethics();emitted=true}
        if method-head(n){methods=true}
      }
      n
    }
    if methods and not emitted{ethics();emitted=true}
    if not emitted{heading[Methods];ethics()}
  }
  let declarations()={
    heading(numbering:none)[Ethical and Legal Declarations]
    part(safe("research-ethics"),"Research ethics",required:true)
    part(safe("informed-consent"),"Informed consent",required:true)
    if not meta.is_blind{part("author-contributions","Author contributions",required:true)}
    part("ai-disclosure","Use of large language models, AI and machine learning tools",required:true)
    part(safe("competing-interests"),"Conflict of interest",required:true)
    if not meta.is_blind{part("funding","Research funding",required:true)}
    part(safe("data-availability"),"Data availability statement",required:true)
  }
  let appendix()={
    if has("appendix"){
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:"S1")
      heading(numbering:none)[Appendix]
      s("appendix")
    }
  }
  let manuscript()={
    front();body-content()
    if not meta.is_blind{part("acknowledgements","Acknowledgments")}
    s("tables");s("figures")
  }
  if mode=="cover-letter"{if not meta.is_blind{title();heading(numbering:none)[Cover letter];s("cover-letter")}}
  else if mode=="declarations"{title();declarations()}
  else if mode=="supplement"{title();part("supplementary","Supplementary material");appendix();bib()}
  else if mode in ("figures","tables"){
    capture(manuscript(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{part("figure-legends","Figure legends")}
  }else{
    title()
    if mode=="revision"{
      capture(manuscript())
      bib();deferred(image,legends:true)
      part("figure-legends","Figure legends")
    }else{
      manuscript();part("figure-legends","Figure legends");bib()
    }
    if mode=="complete"{
      pagebreak(weak:true);declarations()
      if not meta.is_blind{part("cover-letter","Cover letter")}
      part("supplementary","Supplementary material");appendix()
    }else if has("appendix") or has("supplementary"){
      [Supplementary material is supplied separately.]
    }
  }
}
