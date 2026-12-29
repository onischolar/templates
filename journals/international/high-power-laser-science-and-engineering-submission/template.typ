#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(k,default:[])
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let rev=g("revision_mode",d:false) and part=="main"
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:1em)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",n.pos().first())}else{numbering("I.1",..n.pos())})
  show heading:set text(font:latin-sans,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let section(label,b)=if has(b){heading(numbering:none,outlined:false,level:1,label);b}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let ap=s("appendix")
    let nodes=if ap.has("children"){ap.children}else{(ap,)}
    if not nodes.any(n=>n.func()==heading and n.at("depth",default:1)==1){heading(numbering:none)[Appendix A]}
    ap
  }
  let capture(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none {pdf.artifact([#metadata((n:if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))},body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<captured-image>])}
    }
    show selector(text).or(heading,table,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
    pdf.artifact(content)
  }
  if part=="figures"{
    set page(numbering:none)
    show footnote.entry: none
    capture(s("abstract"));capture(s("body"));capture(s("tables"));capture(s("figures"));capture(appendix())
    context{
      for (i,m) in query(<captured-image>).enumerate(){
        if i>0{pagebreak(weak:true)}
        let p=m.value
        align(center,p.body)
        block(width:100%,above:6pt,[Figure #p.n. #if p.title!=none{p.title}])
        if p.note!=none{p.note}
        if p.translated!=none{p.translated}
        p.footnotes
      }
    }
    return
  }
  if part=="supplement"{
    block(width:100%,text(size:18pt,weight:"bold",meta.title))
    section([Supplementary material],s("supplementary"))
    return
  }
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
  let units=authors.map(affiliations).flatten().dedup()
  let marks(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  {
    set par(justify:false,first-line-indent:0pt)
    if has(meta.title){block(width:100%,above:18pt,below:18pt,align(center,text(size:18pt,weight:"bold",meta.title)))}
    if authors.len()>0{
      let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
      block(width:100%,align(center,strong(if names.len()==1{names.first()}else{names.slice(0,-1).join(", ")+[ and ]+names.last()})))
      for (i,u) in units.enumerate(){block(width:100%,align(center,emph([#super(str(i+1)) #u])))}
      for a in authors.filter(a=>a.at("corresponding",default:false) or has(a.at("email",default:""))){
        block(width:100%,text(size:10pt,[#if a.at("corresponding",default:false){[Correspondence to: ]}#a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[. Email: #a.email]}]))
      }
    }
  }
  {
    set par(first-line-indent:0pt)
    if has(s("abstract")){block(width:100%,inset:(x:14.4pt),above:12pt,below:12pt,[#strong[Abstract ]#s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Key words:] #meta.keywords_list.join("; ")])}
  }
  let revision-content(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{block(width:100%,[ #p.captions #if p.note!=none{p.note} #p.footnotes #emph[Artwork supplied separately.]])}else{f}
    }
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,footnotes:p.footnotes,translated:p.translated))<captured-table>])
        block(width:100%,[Insert Table #n here.])
      }else{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((n:none,body:t,title:none,note:none,footnotes:[],translated:none))<captured-table>#block(width:100%,[Table supplied at the end of the manuscript.])])
    }
    content
  }
  if rev{revision-content({s("body");s("tables");s("figures")})}
  else{s("body");s("tables");s("figures")}
  if not meta.is_blind{
    section([Acknowledgements],s("acknowledgements"))
    section([Author contributions],s("author-contributions"))
  }
  heading(level:1,numbering:none,outlined:false)[Competing interests]
  if has(safe("competing-interests")){safe("competing-interests")}
  else if g("competing_interests_status")=="none"{[The authors declare none.]}
  section([Data availability],safe("data-availability"))
  if has(s("supplementary")){
    if part=="complete"{section([Supplementary material],s("supplementary"))}
    else{block(width:100%,emph[Supplementary material supplied separately.])}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  if rev{revision-content(appendix())}else{appendix()}
  if rev{
    context{
      for m in query(<captured-table>){
        let p=m.value
        pagebreak(weak:true)
        if p.n!=none {block(width:100%,below:6pt,[Table #p.n. #if p.title!=none{p.title}])}
        p.body
        if p.note!=none{p.note}
        if p.translated!=none{p.translated}
        p.footnotes
      }
    }
  }
}
