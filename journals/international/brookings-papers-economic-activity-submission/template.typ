#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"")
  let g(k)=meta.at(k,default:"")
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let surnames=if named{g("running_authors")}else{""}
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom,
    footer:context{if counter(page).get().first()>1{align(center,str(counter(page).get().first()))}},
    header:context{set text(font:latin-serif,size:12pt);set par(first-line-indent:0pt);if has(g("conference_season")){[BPEA #g("conference_season")]};h(1fr);if has(surnames){surnames}})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..nums)=>if nums.pos().len()>2 or nums.pos().first()==0{none}else{numbering("I.A.",..nums.pos())})
  show heading.where(level:1):set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>{
    if h.body in ([Introduction],[INTRODUCTION],[Introduction.]){counter(heading).update(0)}
    else{h}
  }
  show heading.where(level:2):h=>context{
    let nums=counter(heading).at(h.location())
    block(inset:(left:.5in),above:12pt,below:8.7pt,sticky:true,emph([#if nums.first()>0{[#numbering(h.numbering,..nums) ]}#h.body]))
  }
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:3):h=>strong([#upper(h.body) ])
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  let body-flow(material)={
    let parts=if material.has("children"){material.children}else{(material,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading)
    if cuts.len()==0{material}else{
      if cuts.first()>0{parts.slice(0,cuts.first()).join()}
      for (i,start) in cuts.enumerate(){
        let depth=parts.at(start).at("depth",default:1)
        {
          set par(first-line-indent:(amount:.5in,all:depth>=2))
          oni-run-in-headings(parts.slice(start,cuts.at(i+1,default:parts.len())).join(),levels:(3,4))
        }
      }
    }
  }
  let ap()=if has(s("appendix")){
    heading(numbering:none)[Online appendix]
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:8.7pt,sticky:true,strong([Appendix #letter. #h.body]))
        show heading.where(level:2):h=>h
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        if cuts.len()==0{heading(level:1,[Appendix])}
        oni-run-in-headings(pieces.slice(start,stop).join(),levels:(3,4))
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  if mode=="appendix"{
    align(right,strong(emph(meta.title)))
    ap()
    refs()
  }else{
    block(width:100%,{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      for a in authors{
        align(right,a.name)
        let affiliations=a.at("affiliation_list",default:())
        if affiliations.len()>0{align(right,emph(affiliations.first().name))}
      }
      align(right,text(size:18pt,weight:"bold",style:"italic",[#meta.title#if named and has(s("disclosure")){footnote([Disclosure and Disclaimer: #s("disclosure")])}]))
    })
    if has(s("abstract")){
      block(width:100%,above:12pt,below:14pt,{
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        [#smallcaps[Abstract] #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
    body-flow(s("body"))
    s("tables")
    s("figures")
    if named and has(s("acknowledgements")){parbreak();[ACKNOWLEDGMENTS #s("acknowledgements")]}
    refs()
    if mode=="complete" and has(s("appendix")){pagebreak(weak:true);ap()}else if has(s("appendix")){block([The online appendix is submitted separately.])}
  }
}
