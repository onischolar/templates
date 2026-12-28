#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let statuses=g("member_statuses").split(";")
  let year=g("conference_year")
  let details=g("conference_details")
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let corr=authors.at(g("corresponding_author_number",d:1) - 1,default:none)
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let footer()=context{
    set text(font:("Times New Roman",)+latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    pad(left:10.8pt,right:42pt,grid(columns:(56%,1fr,auto),column-gutter:7pt,align:(left+top,left+top,right+top),
      [#if has(short){short}#if corr!=none{linebreak();corr.name}],
      [SMC#if has(year){[ #year]}#if has(details){[, #details]}],
      counter(page).display(),
    ))
  }
  set page(paper:"us-letter",margin:(left:12mm,right:12mm,top:13mm,bottom:30.5mm),columns:2,header:none,footer:footer(),footer-descent:20pt,numbering:none)
  set columns(gutter:8.9mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:18pt,leading:1.5pt,spacing:1.5pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:10pt,below:0pt,sticky:true,{
    set text(size:12pt,weight:if it.level==1{"regular"}else{"bold"})
    set par(justify:false,first-line-indent:0pt)
    if it.level==1{upper(it.body)}else{it.body}
  })
  show heading.where(level:3):it=>text(size:10pt,weight:"bold",style:"italic",[#it.body #h(2pt)])
  show heading.where(level:4):it=>text(size:10pt,style:"italic",it.body)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:5pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set align(left)
  set figure(gap:5pt)
  set table(align:left+top,inset:3pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let front-notes=state("smc-front-notes",())
  let float-note(it)=context{
    front-notes.update(n=>n+(it.body,))
    super(str(counter(footnote).at(it.location()).first()))
  }
  let after-float()=context{
    let n=front-notes.get()
    if n.len()>0{counter(footnote).update(0)}
    for note in n{show footnote:it=>[];block(height:0pt,footnote(note))}
  }
  let front(float:false)={
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    grid(columns:(1fr,73.2pt),column-gutter:12pt,align:(left+top,right+top),
      block(width:100%,[
        #text(size:12pt,weight:"bold",[SNAME Maritime Convention#if has(year){[ #year]}])
        #linebreak()
        #if has(details){text(size:10pt,details);linebreak()}
        #if has(year){[Copyright © #year Society of Naval Architects and Marine Engineers (SNAME)];linebreak()}
        #link("https://www.sname.org/")[www.sname.org]
      ]),
      move(dy:-20pt,image("sname-logo.jpeg",width:73.2pt,alt:"Society of Naval Architects and Marine Engineers")),
    )
    v(5.3pt)
    if has(meta.title){block(width:100%,below:24pt,sticky:true,align(center,text(size:18pt,weight:"bold",meta.title)))}
    if named and authors.len()>0{
      let nn=authors.enumerate().map(((i,a))=>[
        #text(size:12pt,weight:"bold",a.name)#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
        #let status=statuses.at(i,default:"")
        #if has(status){[ (#status)]}
      ])
      block(width:100%,nn.join(", "))
      for (i,u) in all-units.enumerate(){block(width:100%,[#str(i+1). #u])}
    }
    if has(s("frontispiece")){
      v(18pt)
      block(width:100%,align(center,block(width:7in,{
        if float{show footnote:it=>float-note(it);s("frontispiece")}else{s("frontispiece")}
      })))
      v(18pt)
    }
    if has(s("abstract")){
      block(width:100%,above:12pt,below:0pt,pad(x:36pt,{
        set text(size:10pt,style:"italic")
        set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        if float{show footnote:it=>float-note(it);s("abstract")}else{s("abstract")}
      }))
    }
  }
  context{
    if oni-exceeds-page(front(),columns:1,share:.6){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:12pt,front(float:true));after-float()}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:0pt,below:6pt,{set par(justify:true,first-line-indent:0pt);[KEY WORDS: #meta.keywords_list.join("; ")]})}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);oni-run-in-headings(s(k),levels:(3,))}
  sec("nomenclature",[Nomenclature])
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  s("tables");s("figures")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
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
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:10pt,below:0pt,sticky:true,{
          set par(justify:false,first-line-indent:0pt)
          text(size:12pt,weight:"regular",[APPENDIX #letter. #upper(it.body)])
        })
        if cuts.len()==0{heading(level:1)[Additional material]}
        oni-run-in-headings(parts.slice(start,end).join(),levels:(3,))
      }
    }
  }
}
