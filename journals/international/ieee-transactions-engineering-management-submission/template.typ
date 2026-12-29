#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k,d: "") = meta.at(k, default:d)
  let has(x) = x not in (none, [], [ ], (), "")
  let mode = g("document_part",d:"main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let two = g("layout") == "two-column" and mode != "title"
  let size = if two { 10pt } else { 12pt }
  let lead = if two { 2pt } else { 15.6pt }
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:if two {(top:19.05mm,bottom:25.4mm,left:16mm,right:16mm)} else {1in}, numbering:"1", number-align:bottom+center)
  set text(font:latin-serif, size:size, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(leading:lead, spacing:lead, justify:two, first-line-indent:(amount:if two { 1em } else { .5in },all:true))
  let nums(..n)={
    let a=n.pos()
    if a.len()==1 { numbering("I.",a.last()) }
    else if a.len()==2 { numbering("A.",a.last()) }
    else if a.len()==3 { numbering("1)",a.last()) }
    else { numbering("a)",a.last()) }
  }
  set heading(numbering:nums)
  show heading:set block(width:100%,above:if two{8pt}else{24pt},below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
  let caps(c)={show regex("[a-z]+"):x=>text(size:.85em,upper(x.text));c}
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:if two{8pt}else{24pt},below:lead,{
    set par(first-line-indent:0pt,justify:false)
    align(center,text(weight:"regular",caps(titled(h))))
  })
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  set math.equation(numbering:"(1)", number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if two{8pt}else{12pt})
  show figure.caption:set par(first-line-indent:0pt, leading:lead, justify:false)
  show figure.caption.where(position:top):it=>context block(width:100%,sticky:true,below:4pt,{
    set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,[#it.supplement #it.counter.display(it.numbering)#linebreak()#caps(it.body)])
  })
  set table(inset:(x:3pt,y:3pt),align:left+top)
  show table:set text(size:if two{8pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:if two{3pt}else{15.6pt},spacing:lead)
  show footnote.entry:set text(size:if two{8pt}else{12pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let affiliation(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let front(title-only:false)={
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,text(size:if two{24pt}else{12pt},weight:"bold",meta.title)))}
    if named and authors.len()>0{
      align(center,authors.map(a=>a.name).join([, ]))
      for a in authors{
        if affiliation(a).len()>0 or has(a.at("email",default:"")){
          align(center,[#a.name#if affiliation(a).len()>0{[ — #affiliation(a).join("; ")]}#if has(a.at("email",default:"")){[, #a.email]}#if a.at("corresponding",default:false){[ (Corresponding author)]}])
        }
      }
    }
    if not title-only{
      if has(s("abstract")){block(width:100%,[ #strong(emph[Abstract—]) #s("abstract") ])}
      if meta.keywords_list.len()>0{block(width:100%,[ #strong(emph[Index Terms—]) #meta.keywords_list.join(", ") ])}
      if has(s("managerial-relevance-statement")) or has(s("body")){
        block(width:100%,sticky:true,strong([Managerial Relevance Statement]))
        if has(s("managerial-relevance-statement")){s("managerial-relevance-statement")}
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}
  let appendix()={
    let body=s("appendix")
    if not has(body){return}
    let pieces=body.at("children",default:(body,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let begin=if i==0{0}else{cuts.at(i)}
      let finish=if cuts.len()==0{pieces.len()}else{cuts.at(i+1,default:pieces.len())}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(begin,finish).join()
      }
    }
  }
  let body()={
    s("body")
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    appendix()
    if named{
      section("Acknowledgment","acknowledgements")
      section("Funding","funding")
      section("Conflicts of Interest","conflicts")
    }
    references()
    if mode=="complete"{section("Online Appendix","supplement")}
    else if has(s("supplement")){block(width:100%,[Supplementary material is submitted as a separate online appendix.])}
    if named{section("Author Biographies","vitae")}
  }
  if mode=="title"{
    front(title-only:true)
    if named{
      section("Acknowledgment","acknowledgements")
      section("Funding","funding")
      section("Conflicts of Interest","conflicts")
      section("Author Biographies","vitae")
    }
  }else if mode=="online-appendix"{
    heading(numbering:none)[Online Appendix]
    s("supplement")
    references()
  }else if two{
    set page(columns:2)
    place(top,scope:"parent",float:true,block(width:100%,front()))
    body()
  }else{
    front()
    body()
  }
}
