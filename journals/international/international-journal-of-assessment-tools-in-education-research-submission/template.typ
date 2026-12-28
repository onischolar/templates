#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let blind=meta.is_blind
  let authors=if blind or mode=="supplement"{()}else{meta.authors}
  let blue=rgb("#244061")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set page(paper:if mode=="title"{"us-letter"}else{"a4"},margin:(top:25mm,bottom:if mode=="title"{20mm}else{25mm},left:25mm,right:25mm),numbering:if mode=="title"{none}else{"1"},number-align:bottom+center,header:context{
    if mode not in ("supplement","title") and counter(page).get().first()>1{
      set text(size:10pt)
      if calc.odd(counter(page).get().first()) and has(g("short_title")){align(right,g("short_title"))}
      else{align(left,[International Journal of Assessment Tools in Education])}
    }
  })
  set par(leading:1.8pt,spacing:5.8pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:blue)
  show heading:set block(width:100%,above:10pt,below:4pt,sticky:true)
  show heading.where(level:1):h=>{show text:upper;h}
  show heading.where(level:2):set block(above:6pt,below:4pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(above:6pt,below:4pt)
  show heading.where(level:4):h=>text(weight:"bold",fill:blue,[#h.body. ])
  show heading.where(level:5):h=>text(weight:"bold",style:"italic",fill:blue,[#h.body. ])
  show heading.where(level:6):set text(style:"italic",weight:"regular")
  set figure(gap:6pt,placement:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:if c.position==top{7pt}else{6pt},below:4pt,align(left,{
    set text(size:11pt)
    if c.numbering!=none{text(fill:blue,weight:"bold",[#c.supplement #context c.counter.display(c.numbering). ])}
    emph(c.body)
  }))
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(width:100%,sticky:true,align(left,p.captions))
      p.body
    }else{
      align(center,p.body)
      block(width:100%,align(left,p.captions))
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let unit(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; ")
  let field(label,v)=if has(v){block([#strong(label): #v])}
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",fill:blue,meta.title))}
  let sect(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let note()=if has(s("acknowledgements")) or has(s("funding")) or has(g("previous_presentation")){
    heading(numbering:none)[Acknowledgments]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("funding")){s("funding");parbreak()}
    if has(g("previous_presentation")){block(g("previous_presentation"))}
  }
  let statements()={
    let pairs=(("Declaration of Conflicting Interests and Ethics","conflicts-of-interest"),("Ethics Committee Approval","ethics"),("Data Availability Statement","data-availability"),("Informed Consent","consent"),("Authorship Contribution Statement","author-contributions"),("Declaration of Generative AI Use","ai-declaration"))
    for (label,k) in pairs{
      let value=s(if blind{k+"-blind"}else{k})
      if has(value){heading(numbering:none,label);value;parbreak()}
    }
  }
  let title-page()={
    set page(paper:"us-letter",margin:(top:25mm,bottom:20mm,left:25mm,right:25mm),numbering:none,header:none)
    set par(leading:1.8pt,spacing:5.8pt)
    show heading.where(level:1):h=>h
    block(width:100%,above:12pt,below:4pt,align(center,text(fill:blue,size:14pt,weight:"bold")[TITLE PAGE]))
    if has(meta.title){heading(numbering:none)[Manuscript title];title()}
    if has(g("short_title")){heading(numbering:none)[Short Title];g("short_title");parbreak()}
    if authors.len()>0{
      heading(numbering:none)[Authors and Affiliations]
      for (i,a) in authors.enumerate(){
        block(strong([Author #(i+1)]))
        field("Full Name",a.name)
        field("Affiliation",unit(a))
        field("ORCID",a.at("orcid",default:""))
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()>0{
        heading(numbering:none)[Corresponding Author]
        for a in contacts{
          field("Full Name",a.name)
          field("Affiliation",unit(a))
          field("Mailing Address",g("corresponding_address",d:a.at("address",default:"")))
          field("Telephone (Mobile)",g("corresponding_phone",d:a.at("phone",default:"")))
          field("Email",a.at("email",default:""))
        }
      }
    }
    if not blind{note()}
    statements()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:4pt,hanging-indent:14.2pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let pieces=a.fields().at("children",default:(a,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      for c in (counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      {
        set heading(numbering:none,supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:10pt,below:4pt,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="title"{title-page()}
  else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    refs()
  }else{
    if mode=="complete"{title-page();pagebreak(weak:true)}
    set par.line(numbering:"1",numbering-scope:"document",number-clearance:6pt) if g("line_numbers",d:true)
    show table:set par.line(numbering:none)
    show figure:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    title()
    if not blind and mode!="complete" and authors.len()>0{
      block(authors.map(a=>a.name).join(", "))
      for a in authors{if has(unit(a)){block(unit(a))}}
    }
    if has(s("abstract")){
      block(width:100%,below:4pt,{
        set text(size:10pt)
        set par(leading:1.5pt,spacing:1.5pt)
        [#text(fill:blue,weight:"bold")[Abstract:] #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,below:5pt,text(size:10pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
    sect("Symbols","symbols")
    sect("Abbreviations","abbreviations")
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    s("tables")
    s("figures")
    if not blind{note()}
    statements()
    refs()
    appendix()
    if has(s("supplement")){
      if mode=="complete"{sect("Supplementary material","supplement")}
      else{block(width:100%,text(style:"italic")[Supplementary material is supplied separately. Select Separate supplement in Document output to export it.])}
    }
  }
}
