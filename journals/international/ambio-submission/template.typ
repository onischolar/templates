#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let kind=meta.at("article_type",default:"Research Article")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let nonempty(x)=x not in (none,[],[ ],"")
  let has(k)=nonempty(s(k))
  let part(k,h)=if has(k){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if meta.at("line_numbers",default:true) and mode in ("main","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:15.6pt,below:15.6pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  set math.equation(numbering:"(1)")
  let title()=block(width:100%,below:15.6pt,text(weight:"bold",size:14pt,meta.title))
  let authors()=if not meta.is_blind{
    for x in a{
      block(width:100%,below:8pt)[#strong(x.name) #if x.at("affiliation",default:"")!=""{linebreak();x.affiliation} #if x.at("address",default:"")!=""{linebreak();x.address} #if x.at("email",default:"")!=""{linebreak();x.email}]
    }
    if nonempty(meta.at("author_positions",default:"")){block(width:100%,meta.author_positions)}
    if nonempty(meta.at("corresponding_phone",default:"")){[Corresponding author telephone: #meta.corresponding_phone];parbreak()}
  }
  let named-cover()={
    title()
    if not meta.is_blind{
      authors()
      if nonempty(meta.at("word_count",default:"")){[Word count: #meta.word_count];parbreak()}
      part("acknowledgements","Acknowledgements")
      part("author-biographies","Author Biographies")
    }
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let capture-images(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{f;return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ambio-figure>])
      block(width:100%,[Insert Fig. #n here.])
    }
    show image:i=>pdf.artifact([#metadata((n:none,body:i,title:none,translated:none,note:none,footnotes:[]))<ambio-figure>#block(width:100%,[Figure artwork is included after the references.])])
    content
  }
  let deferred()=context{
    for x in query(<ambio-figure>).map(m=>m.value){
      pagebreak(weak:true)
      align(center,x.body)
      if x.title!=none or x.n!=none{block(width:100%,[Fig. #x.n. #x.title])}
      if x.translated!=none{x.translated}
      if x.note!=none{x.note}
      x.footnotes
    }
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vs=ns.pos();if vs.len()==1{[Appendix #numbering("S1",..vs)]}else{numbering("S1.1",..vs)}},supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    heading(numbering:none)[Ambio]
    heading(numbering:none)[Supplementary Information]
    [This supplementary information has not been peer reviewed.]
    parbreak()
    [Title: #meta.title]
    parbreak()
    s("supplementary")
    s("appendix")
  }
  if mode=="title-page"{named-cover()}
  else if mode=="cover-letter"{if not meta.is_blind{title();[Article category: #kind];parbreak();s("cover-letter")}}
  else if mode=="supplement"{supplement();bib()}
  else{
    title()
    if not meta.is_blind{authors();if nonempty(meta.at("word_count",default:"")){[Word count: #meta.word_count];parbreak()}}
    if kind!="Comment" or mode=="complete"{part("abstract","Abstract")}
    else if has("abstract"){[An abstract is not accepted for Comments.];parbreak()}
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.sorted(key:it=>lower(it)).join("; ")];parbreak()}
    if mode=="main"{
      capture-images({s("body");part("tables","Tables");s("figures")})
      bib()
      deferred()
      part("figure-legends","Figure legends")
      if has("supplementary") or has("appendix"){[Supplementary information is supplied separately.];parbreak()}
    }else{
      s("body")
      if not meta.is_blind{part("acknowledgements","Acknowledgements")}
      bib()
      part("tables","Tables")
      part("figures","Figures")
      part("figure-legends","Figure legends")
      if not meta.is_blind{part("author-biographies","Author Biographies");part("cover-letter","Cover letter")}
      if has("supplementary") or has("appendix"){pagebreak(weak:true);supplement()}
    }
  }
}
