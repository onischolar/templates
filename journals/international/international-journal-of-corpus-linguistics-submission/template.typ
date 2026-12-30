#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let final=mode=="final"
  let lead=8.7pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1.25cm,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  let h-number(h)=context{if h.numbering!=none{strong([#numbering(h.numbering,..counter(heading).at(h.location()))#if h.depth==1{[.]} ])}}
  show heading:h=>block(width:100%,above:20.7pt,below:8.7pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:12pt,weight:"regular")
    h-number(h)
    if h.depth==1{strong(h.body)}else if h.depth==2{h.body}else{emph(h.body)}
  })
  set enum(numbering:"(i)")
  show enum:set block(above:20.7pt,below:20.7pt)
  show list:set block(above:20.7pt,below:20.7pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show quote.where(block:true):set block(above:20.7pt,below:20.7pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let paired(k,h)=if has(safe(k)){heading(numbering:none,outlined:false,h);safe(k);parbreak()}
  let correspondence()=if named{
    if au.len()>0 or has(s("correspondence")) or has(g("correspondence_address")){
      heading(numbering:none)[Address for correspondence]
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      for a in au{
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        block([#a.name#if units.len()>0{[; #units.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}])
        for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      }
      s("correspondence")
    }
  }
  let abstract()={sec("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.map(lower).join("; ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20.7pt,below:lead,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let capture(x,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,body:body,caption:caption,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<ijcl-image>])
      if not only{block(width:100%,above:6pt,below:6pt,[Figure #n#if caption!=none{[. #caption]} (figure supplied separately.)]);if p!=none{p.note;p.translated;p.footnotes}}
    }
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(table).or(line).or(rect):none
      show figure.where(kind:table):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijcl-hidden-note>])}
      pdf.artifact(x)
    }else{x}
  }
  let content()={
    let body=s("body")
    let pieces=if has(body){body.at("children",default:(body,))}else{()}
    let target=pieces.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methodology","method","methods","materials and methods"))
    if has(safe("data-availability")) and target!=none{
      pieces.slice(0,target+1).join()
      block(width:100%,[Data and code availability: #safe("data-availability")])
      pieces.slice(target+1).join()
    }else{body;paired("data-availability",[Data availability])}
    s("figures");s("tables")
  }
  if mode=="figures"{
    set page(numbering:none)
    set footnote.entry(separator:none)
    show footnote.entry:f=>context{if not query(<ijcl-hidden-note>).any(m=>m.value==f.note.location()){f}}
    capture({content();appendix()},only:true)
    context{
      for (i,x) in query(<ijcl-image>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.caption!=none{block(width:100%,above:6pt,[Figure #x.n. #x.caption])}
        x.note;x.translated;x.footnotes
      }
    }
    return
  }
  if mode=="supplement"{title();sec("supplement",[Online appendix]);return}
  title();abstract()
  if final{capture(content())}else{content()}
  sec("acknowledgements",[Acknowledgements],allow:named)
  sec("funding",[Funding],allow:named)
  paired("ai-declaration",[AI use declaration])
  sec("notes",[Notes])
  if mode!="complete" and has(s("supplement")){block([Online appendix supplied separately.])}
  refs()
  if final{capture(appendix())}else{appendix()}
  correspondence()
  if mode=="complete"{sec("supplement",[Online appendix])}
}
