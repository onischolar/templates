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

  set page(paper:"us-letter",margin:(top:27.78mm,bottom:20mm,left:20mm,right:20mm),header:align(center,block(width:100%,{
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
    strong(g("conference_name",d:"International Congress on Sound and Vibration"))
    if has(g("conference_details")){linebreak();text(size:9pt,g("conference_details"))}
  })),header-ascent:15mm,footer:context{
    if counter(page).get().first()>1{align(right,text(size:11pt,[#counter(page).display()│#counter(page).final().first()]))}
  },footer-descent:5.2mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:("Arial",)+latin-sans,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)

  set math.equation(numbering:"(1)",number-align:left,supplement:[Eq.])
  show ref:it=>context{
    let e=it.element
    if e!=none and e.func()==figure and e.kind==image and e.numbering!=none{link(it.target,[Fig. #numbering(e.numbering,..e.counter.at(e.location()))])}else{it}
  }
  set figure(gap:6pt)
  show:oni-figures
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    if has(meta.title){v(7.3pt);block(width:100%,inset:(left:6mm),below:8pt,text(font:("Arial",)+latin-sans,size:17pt,weight:"bold",hyphenate:false,upper(meta.title)))}
    if named{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let groups=authors.map(unit).dedup()
      for u in groups{
        let names=authors.filter(a=>unit(a)==u).map(a=>a.name)
        block(width:100%,above:4pt,below:4pt,text(size:14pt,if names.len()>1{names.slice(0,names.len()-1).join(", ")+" and "+names.last()}else{names.join("")}))
        if u.len()>0{block(width:100%,emph(u.join("; ")))}
      }
      let a=authors.at(calc.max(0,g("presenting_author",d:1)-1),default:none)
      if a!=none and has(a.at("email",default:"")){block(width:100%,emph([email: #link("mailto:"+a.email,a.email)]))}
    }
  }
  if has(s("abstract")){
    block(width:100%,above:12pt,inset:(left:10mm,right:6mm),{
      set text(size:11pt)
      set par(justify:true,leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,{set par(first-line-indent:5mm);emph([Keywords: #meta.keywords_list.join(", ")])})}
  if has(s("abstract")) or meta.keywords_list.len()>0{v(8pt);align(center,line(length:90%,stroke:1pt));v(16pt)}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])

  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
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
