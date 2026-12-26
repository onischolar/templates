#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(present)}
  let awards=(ms:"Master of Science",ma:"Master of Arts",edd:"Doctor of Education",dnp:"Doctor of Nursing Practice",phd:"Doctor of Philosophy",other:"")
  let award=m("award_title",d:awards.at(m("degree",d:"ms"),default:"Master of Science"))
  let doctoral=m("degree",d:"ms") in ("edd","dnp","phd") or award.starts-with("Doctor")
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let full-title=m("title_lines",d:m("title"))
  let members=if meta.is_blind{()}else{str(m("committee_members")).split("\n").filter(present)}
  let keywords=meta.at("keywords",default:"")
  let caption-size=if m("caption_size",d:"12")=="10"{10pt}else{12pt}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(Continued)]))})
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{p.captions;p.body}else{
      p.body
      if p.kind==image and p.caption!=none{
        block(width:100%,above:12pt,below:12pt,inset:(left:.5in,right:.5in),{
          set text(size:caption-size)
          set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:0pt)
          if p.number!=none{emph(p.number);[. ]}
          p.title
          if p.translated!=none{parbreak();p.translated}
        })
      }else{p.captions}
    }
    if p.note!=none{block(above:.35em,align(left,text(size:caption-size,p.note)))}
    p.footnotes
  })
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:.75in,numbering:none,footer:if not meta.is_blind and names.len()>0 and present(m("copyright_year")){align(center,[© #m("copyright_year"), #names.join(", "), CC-BY-NC-ND 4.0])}else{none},footer-descent:0pt)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show heading.where(level:4):set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show heading.where(level:1):set block(above:15.6pt+6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:15.6pt+6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(above:15.6pt+6pt,below:15.6pt,sticky:true)
  show heading.where(level:4):set block(above:15.6pt+6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set align(left)
  show heading.where(level:4):set align(left)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:4):set heading(outlined:false)
  show heading.where(level:5):set heading(outlined:false)
  show heading.where(level:6):set heading(outlined:false)
  {
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    align(center,{
      if present(full-title){strong(str(full-title).split("\n").map(upper).join(linebreak()))}
      v(12pt)
      strong[A #work By]
      if names.len()>0{v(12pt);strong(names.join(", "))}
      if not meta.is_blind and present(m("orcid")){linebreak();strong[ORCID iD: #m("orcid")]}
      v(12pt)
      strong[California State University, Fullerton]
      if present(m("submission_date")){linebreak();strong(m("submission_date"))}
      v(3pt)
      line(length:78%,stroke:.6pt)
    })
    v(6pt)
    let field(label,body)={
      if present(body){
        strong(label)
        linebreak()
        block(width:100%,inset:(left:.5in),body)
        v(9pt)
      }
    }
    field([In partial fulfillment of the degree:],award)
    field([Department:],m("department"))
    if members.len()>0{field([Approval Committee:],members.join(linebreak()))}
    if present(s("abstract")) or names.len()>0{strong[DOI:];v(15pt)}
    if present(keywords){field([Keywords:],keywords)}
    if present(s("abstract")){
      strong[Abstract:]
      set text(size:if m("abstract_size",d:"12")=="10"{10pt}else{12pt})
      set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:.5in,all:true))
      parbreak()
      s("abstract")
    }
  }
  jump()
  set page(numbering:"i",number-align:bottom+center,header:none,footer:auto,footer-descent:0pt)
  counter(page).update(2)
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:3pt,spacing:8pt)
      show outline.entry.where(level:1):it=>link(it.element.location(),it.indented(it.prefix(),upper(it.body())+box(width:1fr,repeat[.])+it.page()))
      outline(title:none,depth:3,indent:.25in)
    },listed:false)
  }
  context for (kind,title) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(title,{
        set par(first-line-indent:0pt,leading:3pt,spacing:12pt)
        grid(columns:(1fr,auto),if kind==table{[Table]}else{[Figure]},[Page])
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if not meta.is_blind and present(s("acknowledgements")){front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  if present(s("body")) or present(s("appendix")) or present(s("bibliography")){
    jump()
    counter(page).update(1)
    set page(numbering:"1",number-align:top+right,header:auto,footer:none,header-ascent:0pt)
    counter(heading).update(0)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:1):it=>align(center,if it.numbering==none{upper(it.body)}else{[CHAPTER #counter(heading).get().first()\ #upper(it.body)]})
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:5):it=>strong[#it.body. ]
    show heading.where(level:6):it=>strong(emph[#it.body. ])
    let items(c)=if c.has("children"){c.children}else{(c,)}
    let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
    let output(c)={
      for x in items(c){
        if major(x){jump()}
        x
      }
    }
    let chapter-figures=m("figure_numbering",d:"continuous")=="chapter"
    show heading.where(level:1):it=>{
      if chapter-figures and it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    set figure(gap:6pt)
    show figure.where(kind:table):set figure(numbering:if chapter-figures{n=>numbering("1.1",counter(heading).get().first(default:1),n)}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-figures{n=>numbering("1.1",counter(heading).get().first(default:1),n)}else{"1"})
    set figure.caption(separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:caption-size)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:set block(width:100%,inset:(bottom:3pt),sticky:true)
    show figure.caption:set align(left)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)")
    show quote.where(block:true):set par(first-line-indent:0pt,leading:3pt,spacing:12pt)
    if present(s("body")){output(oni-run-in-headings(s("body"),levels:(5,6)))}
    if present(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A",ns.pos().first())])
      show heading.where(level:1):set heading(supplement:[])
      show heading.where(level:1):it=>align(center,if it.numbering==none{upper(it.body)}else{[APPENDIX #numbering("A",counter(heading).get().first())\ #upper(it.body)]})
      show figure:set figure(outlined:false)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:table):set figure(numbering:n=>numbering("A1",counter(heading).get().first(default:1),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A1",counter(heading).get().first(default:1),n))
      set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(default:1),n))])
      output(oni-run-in-headings(s("appendix"),levels:(5,6)))
    }
    if present(s("bibliography")){
      jump()
      heading(numbering:none,[REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:12pt,hanging-indent:.5in)
    }
  }
}
