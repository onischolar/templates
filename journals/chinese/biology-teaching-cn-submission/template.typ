#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let present(c) = c not in (none, "", [], [ ])
  let get(k) = meta.at(k,default:none)
  let slot(k) = slots.at(k,default:[])
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let units = authors.map(a=>a.affiliation_list).flatten()
  let unique = units.map(u=>u.name).filter(present).dedup()
  let translation(u) = {
    let a = units.find(x=>x.name==u and present(x.at("name_en",default:none)))
    if a!=none {a.name_en}
  }
  let author(a,en:false) = {
    let name = if en {a.at("name_en",default:none)} else {a.name}
    let nums = a.affiliation_list.map(u=>u.name).filter(u=>u in unique)
      .dedup().map(u=>str(unique.position(x=>x==u)+1))
    [#name#if unique.len()>1 and nums.len()>0 {super(nums.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:612.27pt,height:824.88pt,
    margin:(x:65.3pt,top:76pt,bottom:59pt),
    columns:2,
    header:context {
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt)
      let n = counter(page).get().first()
      let title = [生物学教学]
      let folio = [· #n ·]
      grid(columns:(1fr,1fr),align:(left,right),
        if calc.rem(n,2)==1 {title} else {folio},
        if calc.rem(n,2)==1 {folio} else {title})
      line(length:100%,stroke:.35pt)
    },
    header-ascent:10pt)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let full(c,fs:10.5pt,pitch:15.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(
    width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
      align(where,c)
    })
  let front = {
    full(meta.title,font:zh-strong,fs:19.5pt,pitch:26pt,where:center,below:13pt)
    if authors.len()>0 {
      full(authors.map(a=>author(a)).join("　"),font:zh-kai,fs:11pt,pitch:15.5pt,where:center,below:4pt)
      if unique.len()>0 {
        full([(#unique.enumerate().map(((i,u))=>[#if unique.len()>1 {[#(i+1) ]}#u]).join("；"))],
          fs:8pt,pitch:13pt,where:center,below:12pt)
      }
    }
    pad(x:20pt,{
      if present(slot("abstract")) {full([#text(font:zh-strong)[摘　要]#h(1em)#slot("abstract")],fs:8pt,pitch:13pt)}
      if meta.keywords_list.len()>0 {full([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("　")],fs:8pt,pitch:13pt)}
    })
    if present(get("title_en")) {
      full(get("title_en"),font:latin-serif,weight:"bold",fs:14pt,pitch:20pt,where:center,above:12pt,below:4pt)
    }
    let names = authors.filter(a=>present(a.at("name_en",default:none)))
    if names.len()>0 {
      full(names.map(a=>author(a,en:true)).join(", "),font:latin-serif,fs:11pt,pitch:15.5pt,where:center,below:4pt)
    }
    let enunits = unique.enumerate().filter(((i,u))=>present(translation(u)))
    if enunits.len()>0 {
      full([(#enunits.map(((i,u))=>[#if unique.len()>1 {[#(i+1) ]}#translation(u)]).join("; "))],
        font:latin-serif,fs:10.5pt,pitch:15.5pt,where:center,below:12pt)
    }
    if present(slot("abstract-en")) {
      full([#strong[Abstract]#h(1em)#slot("abstract-en")],font:latin-serif,fs:10pt,pitch:15.5pt,above:8pt)
    }
    if meta.keywords_en_list.len()>0 {
      full([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("; ")],
        font:latin-serif,fs:10pt,pitch:15.5pt)
    }
  }
  place(top,scope:"parent",float:true,clearance:15.5pt,front)
  set heading(numbering:"1.1")
  show heading.where(level:1): set block(above:5pt,below:5pt,sticky:true)
  show heading.where(level:1): set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:2): set text(font:zh-kai)
  show heading.where(level:3): set text(font:zh-kai)
  set footnote.entry(gap:3pt,clearance:10pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:h(1em))
  show figure.where(scope:"column"): f=>{place.flush();f}
  show figure.where(kind:image): set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:zh-serif,size:9pt,weight:"regular")
  show figure.caption.where(kind:table): set text(font:zh-strong)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(stroke:.45pt,align:left+top,inset:(x:3pt,y:2pt))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  let inline-title(it)=context [
    #h(-2em)#text(font:zh-kai,size:10.5pt,weight:"regular")[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)#it.body]#h(1em)
  ]
  show heading.where(level:2):inline-title
  show heading.where(level:3):inline-title
  show heading.where(level:4):inline-title
  show heading.where(level:5):inline-title
  show heading.where(level:6):inline-title

  oni-run-in-headings(slot("body"),levels:(2,3,4,5,6))
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if present(slot("appendix")) {render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]}, transform:x=>oni-run-in-headings(x,levels:(2,3,4,5,6)))}
  if named and present(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
  if named and present(get("funding")) {
    [（基金项目：#get("funding")）]
    parbreak()
  }
  if present(slot("bibliography")) or slots.bib_entries.len()>0 {
    heading(numbering:none)[主要参考文献]
    render-bib(slot("bibliography"),size:8pt,leading:4pt)
  }
  if named {
    for (k,lab) in (("first_bio","第一作者简介"),("corresponding_bio","通信作者简介")) {
      if present(get(k)) {full([#strong[#lab：]#get(k)],fs:9pt,pitch:13pt,above:4pt,below:4pt)}
    }
  }
}
