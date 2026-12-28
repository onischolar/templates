#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(key)=slots.at(key,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let mode=meta.at("output_part",default:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  let name-line()={
    if authors.len()>0{
      block(width:100%,below:5pt,authors.map(a=>{
        let marks=unit(a).map(u=>numbering("a",units.position(b=>b==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in contacts{if a.at("email",default:"")!=""{[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}}
    }
  }
  let part(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)")
  let fig-size=9pt
  show figure.caption:set text(size:fig-size)
  show table:set text(size:fig-size)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  if mode=="supplement"{
    set page(paper:"us-letter",margin:1in,numbering:"S1",number-align:bottom+center)
    set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if has(meta.title){block(below:12pt,sticky:true,strong([Supporting Information for #meta.title]))}
    name-line()
    set heading(numbering:"S1.1")
    set figure(numbering:n=>[S#n])
    set math.equation(numbering:n=>[(S#n)])
    outline(title:[Contents],depth:2)
    s("supporting-information")
    if has(s("supporting-information")) and has(s("bibliography")) {
      heading(numbering: none)[Supporting References]
      render-bib(s("bibliography"), size: 12pt, leading: 6pt, entry-spacing: 6pt)
    } else if has(s("supporting-information")) and has(s("bib_manual")) {
      heading(numbering: none)[Supporting References]
      s("bib_manual")
    }
    return
  }
  set page(paper:"us-letter",margin:(x:.76in,y:.5in),columns:2,numbering:"1",number-align:bottom+right)
  set columns(gutter:.32in)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:4pt,sticky:true)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if has(meta.title){block(width:100%,below:9pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
    name-line()
    if has(s("toc-graphic")){
      align(left,block(width:3.25in,{
        show figure:it=>it.body
        s("toc-graphic")
      }))
    }
    if has(s("abstract")) {
      show footnote: f => [(#f.body)]
      block(width:100%,above:7pt,below:5pt,[#strong[ABSTRACT:] #s("abstract")])
    }
  })
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or has(s("toc-graphic")) {
    place(top,scope:"parent",float:true,clearance:10pt,front)
  }
  {
    show heading: h => metadata(h.body)
    slots.body
  }
  part("data-availability",[Data Availability Statement])
  part("supporting-information-summary",[Supporting Information])
  if has(s("supporting-information")) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting Information: Not included in this submission — export Export part → Supporting Information.]))
  }
  if named{part("author-information",[Author Information]);part("biography",[Author Biographies]);part("acknowledgements",[Acknowledgments])}
  part("notes",[Notes])
  part("abbreviations",[Abbreviations])
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}
}
