#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let intact(x)=x not in (none,"",[])
  let mode=meta.at("output",default:"working")
  let named = not meta.is_blind and mode in ("working","manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(person=>person.name))
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:14.4pt,leading:2.8pt,spacing:2.8pt,justify:false)
  set page(paper:"us-letter",margin:(x:1.5in,y:1in),numbering:"1",number-align:bottom+right,footer-descent:24pt)
  let row(c,sz:11pt,above:3pt,below:3pt,keep:false)=block(width:100%,above:above,below:below,sticky:keep,{
    set text(size:sz)
    set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt,justify:false)
    align(left,c)
  })
  let head(c,level)=row(text(font:latin-sans,if level <= 2{strong(c)}else{emph(c)}),sz:if level==1{12pt}else if level==2{10pt}else{11pt},above:if level==1{6pt}else if level==2{12pt}else{4.8pt},below:if level < 3{6pt}else{9pt},keep:true)
  let pairs=g("author_emails").split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).filter(p=>p.len()==2)
  let corresponding=g("corresponding_author")
  let aff(u)=if intact(u.at("name_en",default:"")){u.name_en}else{u.name}
  let author-line(person)={
    let addresses=person.affiliation_list.map(aff).filter(intact).dedup().join("; ")
    let hit=pairs.find(x=>x.first()==person.name)
    let email=if hit!=none{hit.last()}else{person.at("email",default:"")}
    let mark=if corresponding==person.name{[ (corresponding author)]}else{[]}
    row([#h(14.4pt)#text(font:latin-sans,strong(person.name+mark))#if intact(addresses){[, #addresses]}#if intact(email){[, #email]}],sz:10pt,above:2.8pt,below:2.8pt)
  }
  let render-objects(doc)={
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):it=>context {
      let gap=text.size+par.leading
      if it.placement==none {block(above:gap,below:gap,it)}
      else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
    }
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
      set text(size:if c.kind==table{10pt}else{9pt})
      set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
      align(left,[#c.supplement #c.counter.display(c.numbering). #c.body])
    })
    set table(stroke:(x,y)=>if y==0{(top:.8pt,bottom:.45pt)}else{none},align:left+top,inset:5pt)
    show table.cell:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
    doc
  }
  if mode=="appendix" {
    set heading(numbering:none)
    show heading:hd=>head(hd.body,hd.depth)
    head([Appendix],1)
    if intact(s("appendix")){render-objects(s("appendix"))}
    else if intact(s("body")){render-objects(s("body"))}
    if intact(s("bibliography")){
      head([References],1)
      render-bib(s("bibliography"),size:11pt,leading:2.8pt,hanging-indent:14.4pt,entry-spacing:2.8pt)
    }
  }else{
    row(text(font:latin-sans,strong(meta.title)),sz:14pt,below:18pt,keep:true)
    for person in people{author-line(person)}
    if intact(s("abstract")){
      block(width:100%,above:6pt,below:6pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        [#strong([Abstract:]) #s("abstract")]
      })
    }
    if meta.at("keywords_list",default:()).len()>0{row([#strong([Keywords:]) #meta.keywords_list.join(", ")],sz:9pt,below:9pt)}
    set heading(numbering:"1.1")
    show heading:hd=>context{
      let number=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.6em)]}
      head(number+hd.body,hd.depth)
    }
    if intact(s("body")){render-objects(s("body"))}
    if named and (intact(s("acknowledgements")) or intact(g("ai_disclosure"))) {
      head([Acknowledgments],1)
      if intact(s("acknowledgements")){s("acknowledgements")}
      if intact(g("ai_disclosure")){g("ai_disclosure")}
    }
    if named and intact(g("author_contribution")){head([Author contribution],1);g("author_contribution")}
    if intact(s("bibliography")){
      head([References],1)
      render-bib(s("bibliography"),size:11pt,leading:2.8pt,hanging-indent:14.4pt,entry-spacing:2.8pt)
    }
    if mode == "manuscript" {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Appendix: Not included in this submission — export Output → Separate appendix.]))
      }
    }
    if mode=="working" and intact(s("appendix")){
      pagebreak(weak:true);head([Appendix],1);render-objects(s("appendix"))
    }
  }
}
