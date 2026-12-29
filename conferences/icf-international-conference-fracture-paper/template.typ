#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let face=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let corr=authors.at(m("corresponding_author",d:1)-1,default:none)
  let corrmail=if corr!=none{corr.at("email",default:"")}else{""}
  let running=if not named or authors.len()==0{""}else if has(m("running_author")){m("running_author")}else{authors.first().name}
  let banner=grid(columns:(30mm,1fr,30mm),align:center+horizon,
    if m("edition_logos",d:true){image("icf-logo.jpeg",width:17.42mm,alt:"International Congress on Fracture emblem")},
    block(width:100%,align(center,block(width:128pt,text(font:sans,size:10pt,weight:"bold",[ #m("edition_name") #linebreak() #m("edition_date") ])))),
    if m("edition_logos",d:true){image("icf16-logo.png",width:25.71mm,alt:"ICF16 Melbourne")})
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:none,
    header:context if here().page()>1{align(center,text(font:sans,size:10pt,style:"italic",[ #if has(running){running;if authors.len()>1{[ et al.]};[, ]}#m("edition_short")#if has(m("paper_id")){[ Paper #m("paper_id")]} ]))})
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:4.18pt,spacing:8pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(font:sans,size:11pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:sans,size:10pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:center+horizon,inset:4pt)
  show table.cell:set text(size:11pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  place(top,dy:-12mm,banner)
  v(8mm)
  if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(font:sans,size:14pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    block(width:100%,below:5pt,align(center,text(font:sans,size:11pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}#if a==corr{text("*")}]).join(", "))))
    for (i,u) in all-units.enumerate(){block(width:100%,above:5pt,align(center,text(size:12pt,style:"italic",[#super(str(i+1))#u])))}
  }
  if has(s("abstract")){
    block(width:100%,above:8pt,below:2pt,sticky:true,text(size:12pt,weight:"bold",[Abstract]))
    {set text(size:11pt);s("abstract")}
  }
  if meta.keywords_list.len()>0{block(width:100%,[ #emph[Keywords:] #meta.keywords_list.join("; ") ])}
  if named and corr!=none and (has(corrmail) or has(m("correspondence_address"))){block(width:100%,below:16pt,text(size:9pt,[Corresponding author: #corr.name#if has(m("correspondence_address")){[, #m("correspondence_address")]}#if has(corrmail){[, #corrmail]}]))}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:8mm)}
    else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")){
    let mat=s("appendix")
    let pieces=mat.at("children",default:(mat,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
}
