#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:), slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let blind=get("is_blind")==true
  let authors=if blind {()} else {get("authors",d:())}
  let mark(a)=a.at("corresponding",default:false)==true
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let unit-id(u)=numbering("a",orgs.position(s=>s.name==u.name)+1)
  let unit-name(u)=if has(u.at("name_en",default:"")) {u.name_en} else {u.name}
  let author-name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let lead=16.6pt
  let band(title,body)=if has(body){
    block(width:100%,sticky:true,above:lead,below:lead,strong(title))
    body
    parbreak()
  }
  set document(title:meta.title,author:authors.map(author-name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:context align(center,str(counter(page).get().first())))
  set text(font:latin-serif,size:12pt,top-edge:11pt,bottom-edge:0pt,hyphenate:false,lang:"en")
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",number-clearance:8pt)
  set heading(numbering:"1.1")
  show heading:h=>block(width:100%,above:lead+13.8pt,below:lead,sticky:true,[
    #if h.numbering!=none{counter(heading).display(h.numbering);[. ]}
    #if h.depth==1{strong(h.body)}else{emph(h.body)}
  ])
  set figure(placement:none,gap:6pt)
  set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure:set par.line(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set block(breakable:true)
  set table(stroke:(x,y)=>if y==0 {(bottom:.5pt)}else{none},inset:(x:6pt,y:4pt),fill:none)
  show table:t=>block(stroke:(top:.5pt,bottom:.5pt),breakable:true,t)
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  block(width:100%,sticky:true,below:lead,strong(meta.title))
  if authors.len()>0 {
    authors.map(a=>[
      #author-name(a)#let u=units(a)
      #if u.len()>0{super(u.map(unit-id).join(","))}
      #if mark(a){super("*")}
    ]).join([, ])
    parbreak()
    for (i,u) in orgs.enumerate() { [#super(numbering("a",i+1)) #unit-name(u)]; parbreak() }
    for a in authors {
      let e=a.at("email",default:"")
      if has(e){ [#if mark(a){[Corresponding author: ]}#author-name(a), #link("mailto:"+e,e)]; parbreak() }
    }
  }
  let ab=slots.at("abstract",default:none)
  let kw=get("keywords_list",d:())
  band([Abstract],ab)
  if kw.len()>0{[#strong[Keywords:] #kw.join("; ")];parbreak()}
  {
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.body
  }
  let app=slots.at("appendix",default:none)
  if has(app){
    let parts=if app.func()==[].func(){app.children}else{(app,)}
    let n=0
    let reset()={
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    reset()
    counter(heading).update(0)
    for p in parts{
      if p.func()==heading and p.depth==1{
        n+=1
        reset()
        set heading(numbering:(..a)=>if a.pos().len()==1{[Appendix #numbering("A",a.pos().first())]}else{numbering("A.1",..a)})
        p
      }else{
        let i=calc.max(n,1)
        set heading(numbering:(..a)=>numbering("A.1",..a))
        set figure(numbering:v=>numbering("A.1",i,v))
        set math.equation(numbering:v=>[(#numbering("A.1",i,v))])
        p
      }
    }
  }
  if not blind {
    band([Acknowledgements],slots.at("acknowledgements",default:none))
    band([Funding],get("funding_statement"))
    band([Declaration of competing interest],get("conflict_statement"))
    band([Data availability],get("data_statement"))
  }
  band([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],slots.at("ai-declaration",default:none))
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(slots.at("bibliography",default:none)){
    band([References],{(slots.at("bib_manual", default: none));oni-bib-default(mode:"hanging",entries:refs,leading:lead,entry-spacing:lead,hanging-indent:18pt)})
  }
}
