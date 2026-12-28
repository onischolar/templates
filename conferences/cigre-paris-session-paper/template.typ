#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}

  let mode=g("document_part",d:"full")
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.87pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)

  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:15.87pt,below:15.87pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show:oni-figures.with(layout:p=>{
    if p.number==none{oni-figure-layout(p)}
    else{
      let cap=block(width:100%,sticky:true,{set par(first-line-indent:0pt,justify:false);align(center,[#p.number – #if p.title!=none{p.title}])})
      p.words
      if p.above{cap;if p.translated!=none{align(center,p.translated)};v(5pt)}
      p.body
      if not p.above{v(5pt);cap;if p.translated!=none{align(center,p.translated)}}
      if p.note!=none{block(width:100%,above:4pt,{set par(first-line-indent:0pt,justify:false);align(center,p.note)})}
      p.footnotes
    }
  })

  let banner()={
    let details={set par(justify:false,leading:2pt,spacing:2pt);if has(g("conference_name",d:"Paris Session")){strong(g("conference_name",d:"Paris Session"))};if has(g("conference_details")){linebreak();g("conference_details")}}
    if mode=="full"{
      place(top+left,dx:-25mm,dy:-25mm,block(width:210mm,height:24mm,fill:rgb("#007C4D"),inset:(x:11mm,y:6mm),{
        set text(fill:white,size:12pt)
        grid(columns:(1fr,1fr),align:(left+top,right+top),strong[CIGRE],details)
      }))
    }else{
      place(top+left,dx:-25mm,dy:-25mm,block(width:210mm,height:24mm,inset:(x:1mm,y:1mm),{
        grid(columns:(1fr,2fr),align:(left+top,right+top),block(width:58mm,fill:rgb("#007C4D"),inset:8pt,text(fill:white,weight:"bold",[CIGRE])),block(inset:8pt,text(fill:rgb("#007C4D"),details)))
      }))
    }
  }
  let ident()={
    if named and authors.len()>0{
      let countries=g("author_countries").split(regex(";[ ]*"))
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).join(", ")
      for row in range(0,authors.len(),step:4){
        let group=authors.slice(row,calc.min(row+4,authors.len()))
        grid(columns:(1fr,)*group.len(),column-gutter:8pt,row-gutter:8pt,..group.enumerate().map(pair=>{
          let (j,a)=pair
          align(center,block(width:100%,{
            set par(justify:false,leading:3.87pt,spacing:3.87pt)
            strong([#a.name#if row+j==0{[\*]}])
            if has(unit(a)){linebreak();unit(a)}
            if has(countries.at(row+j,default:"")){linebreak();countries.at(row+j)}
            if has(a.at("email",default:"")){linebreak();link("mailto:"+a.email,a.email)}
          }))
        }))
        if row + group.len() < authors.len(){v(8pt)}
      }
    }
  }
  let front()={
    v(12pt)
    {
      set par(justify:false,first-line-indent:0pt)
      if mode=="full" and has(g("paper_id")){block(width:100%,align(center,text(size:14pt,weight:"bold",[Paper ID – #g("paper_id")])))}
      if has(g("study_committee")){block(width:100%,align(center,text(size:14pt,weight:"bold",g("study_committee"))))}
      if has(g("preferential_subject")){block(width:100%,align(center,text(size:14pt,weight:"bold",g("preferential_subject"))))}
      if has(meta.title){block(width:100%,above:24pt,below:19pt,align(center,text(size:if mode=="full"{16pt}else{14pt},weight:"bold",hyphenate:false,meta.title)))}
      ident()
    }
  }
  if mode=="synopsis"{
    set page(footer:align(right,text(size:12pt,context counter(page).display())),footer-descent:2mm)
    banner()
    front()
    v(15.87pt)
    if has(s("abstract")){s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt)[#strong[Keywords:] #meta.keywords_list.sorted().join(", ")]}
    if ("body","appendix","tables","figures","bibliography","bib_manual","supplementary").any(k=>has(s(k))){notice([The full manuscript is in the Full paper export.])}
    return
  }
  banner()
  context{
    let f=front()
    let h=measure(f,width:16cm).height
    f
    v(calc.max(0pt,(if named and authors.len()>0{456pt}else{441pt})-h))
  }
  let capitalize-keyword(k)={
    let chars=k.clusters()
    if chars.len()==0 or k.starts-with(regex("^[a-z][A-Z]")){k}
    else{upper(chars.first())+chars.slice(1).join("")}
  }
  let keywords=meta.keywords_list.map(k=>k.split(" ").map(capitalize-keyword).join(" ")).join(" - ")
  block(width:100%,sticky:true,text(size:14pt,weight:"bold",[SUMMARY]))
  context{
    let a=s("abstract")
    if has(a){a}
    let h=if has(a){measure(a,width:16cm).height}else{0pt}
    // Preserve the original one-line anchor; reserve additional keyword lines from the fixed cover spacing.
    let extra=if has(keywords){calc.max(0pt,measure([#keywords],width:16cm).height - measure([A],width:16cm).height)}else{0pt}
    v(calc.max(0pt,176pt - h - extra))
  }
  block(width:100%,sticky:true,text(size:14pt,weight:"bold",[KEYWORDS]))
  if has(keywords){keywords}
  if ("body","bibliography","bib_manual","appendix","tables","figures","supplementary","acknowledgements","funding").any(k=>has(s(k))){
    pagebreak(weak:true)
    counter(page).update(1)
    set page(footer:align(right,text(size:12pt,context counter(page).display())),footer-descent:2mm)
    s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])

    heading(numbering:none)[BIBLIOGRAPHY]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.87pt,entry-spacing:3.87pt,hanging-indent:0pt)}else if has(s("bib_manual")){s("bib_manual")}
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#[Appendix] #letter. #it.body]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
  }

    sec("supplementary",[Supplementary material])
  }
}
