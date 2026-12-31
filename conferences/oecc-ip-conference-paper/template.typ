#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let v=u.at("name_en",default:"")
    if has(v){v}else{u.at("name",default:"")}
  }).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let mark(i)="*"*(i+1)
  let marks(a)=units(a).map(u=>mark(orgs.position(x=>x==u))).join(",")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:25mm),columns:2,numbering:none)
  set columns(gutter:6mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:4mm,all:true),leading:1.55pt,spacing:2pt)
  let nums(..a)={
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:10pt,weight:"regular")
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set block(above:6pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:4pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):smallcaps
  show table:set text(size:8pt)
  set table(inset:2pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:2pt)
    align(center,block(below:12pt,text(size:24pt,meta.title)))
    if authors.len()>0{
      align(center,text(size:11pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}]).join([, ],last:[ and ])))
      v(3pt)
      for (i,u) in orgs.enumerate(){align(center,text(size:9pt,[#super(mark(i)) #u]))}
      for a in authors{
        let pieces=("department","location","address","present_address","email","orcid","note").map(k=>a.at(k,default:"")).filter(has)
        if pieces.len()>0{
          align(center,text(size:9pt,[#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}: #pieces.join("; ")]))
        }
      }
    }
  }
  context place(top+left,scope:"parent",float:true,clearance:9pt,block(width:100%,front))
  if not blind{
    let fund=meta.at("funding",default:"")
    if has(fund) or has(s("title-note")) or has(s("author-note")){
      footnote(numbering:n=>none,{if has(fund){fund;parbreak()};s("title-note");s("author-note")})
      counter(footnote).update(0)
    }
  }
  if has(s("abstract")){block(above:2pt,below:5pt,{
    set text(size:9pt,weight:"bold")
    set par(first-line-indent:(amount:4mm,all:true),leading:2pt)
    {set par(first-line-indent:0pt);align(left,text(size:10pt,weight:"bold",[Abstract]))}
    s("abstract")
  })}
  if meta.keywords_list.len()>0{block(above:3pt,below:6pt,text(size:9pt,weight:"bold",[Keywords: #meta.keywords_list.join(", ")]))}
  s("body");s("figures");s("tables");s("figure-legends")
  if has(s("appendix")){
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let ack=s(if blind{"anonymous-acknowledgements"}else{"acknowledgements"})
  if has(ack) or has(s("ai-disclosure")){
    heading(numbering:none)[Acknowledgment]
    if has(ack){ack}
    if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
}
