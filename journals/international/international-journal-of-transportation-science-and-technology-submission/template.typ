#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let avail(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:g("paper_size",d:"us-letter"),margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:1.8pt,spacing:1.8pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if g("line_numbers",d:true) and mode in ("manuscript","complete","title")
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:13.8pt,below:13.8pt)
  set figure(gap:4pt)
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if c.supplement==[Table]{
      align(left,{
        if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering)];linebreak()}
        c.body
      })
    }else{
      align(center,[#if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering). ]}#c.body])
    }
  })
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let section(label,k)=if avail(k){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:13.8pt,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    for a in people{
      block(width:100%,sticky:true,[#strong(a.name)#if aff(a).len()>0{super(aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people.filter(a=>a.at("corresponding",default:false)){
      block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}])
    }
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    section("Correspondence details","contact-details")
    section("Present address","present-address")
  }
  let declarations()={
    if named{
      heading(numbering:none)[Acknowledgements and Declarations]
      if avail("acknowledgements"){s("acknowledgements");parbreak()}
      if avail("funding"){s("funding");parbreak()}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.];parbreak()}
      section("Publication declaration","publication-declaration")
      section("Author approval","author-approval")
      section("Author contributions","author-contributions")
      if avail("conflicts"){section("Conflict of interest","conflicts")}else if g("conflicts_status")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare no conflict of interest.];parbreak()}
      section("Human subjects and ethics","ethics")
      section("Informed consent","consent-participate")
      section("Data availability","data-availability")
      section("AI use declaration","ai-declaration")
    }else{
      section("Ethics","anonymous-ethics")
      section("Data availability","anonymous-data-availability")
      section("AI use declaration","anonymous-ai-declaration")
    }
  }
  let refs()=if avail("bibliography") or avail("bib_manual"){
    heading(numbering:none)[References]
    if avail("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    if avail("graphical-abstract"){
      heading(numbering:none)[Graphical abstract]
      {set figure(numbering:none);s("graphical-abstract")}
      counter(figure.where(kind:image)).update(0)
    }
    section("Highlights","highlights")
  }
  let appendix()=if avail("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:13.8pt,below:13.8pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{title();identity()}
  else if mode=="declarations"{title();declarations()}
  else if mode=="highlights"{title();section("Highlights","highlights")}
  else if mode=="graphical-abstract"{title();set figure(numbering:none);section("Graphical abstract","graphical-abstract")}
  else if mode=="supplement"{title();section("Supplementary material","supplement");if avail("supplement"){refs()}}
  else{
    title();identity()
    if avail("abstract") or meta.keywords_list.len()>0 or avail("body") or avail("graphical-abstract") or avail("highlights"){pagebreak(weak:true)}
    abstract()
    s("body")
    s("tables")
    s("figures")
    appendix()
    declarations()
    refs()
    if mode=="complete"{if avail("supplement"){pagebreak(weak:true);section("Supplementary material","supplement")}}
    else if avail("supplement"){block(width:100%,above:6pt,below:6pt,text(style:"italic",[Supplementary material is supplied in a separate file.]))}
  }
}
