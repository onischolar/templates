#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.27pt
  let pitch=15.3pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.28pt,height:807.87pt,margin:(x:66.7pt,top:75pt,bottom:44pt),
    header-ascent:14pt,footer:none,
    header:context block(width:100%,{
      let n=counter(page).get().first()
      let num=[· #n ·]
      let h=[广西民族研究]
      set text(font:zh-serif,size:10.27pt)
      grid(columns:(1fr,1fr),align:(left,right),
        if calc.odd(n){h}else{num},if calc.odd(n){num}else{h})
      v(2pt)
      line(length:100%,stroke:.4pt)
    }))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let full(c,font:zh-serif,sz:size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,sticky:true,align(where,{
      set text(font:font,size:sz,weight:weight,top-edge:sz,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - sz),spacing:lead,justify:false)
      c
    }))
  let fund=not meta.is_blind and g("funding")!=""
  let ack=not meta.is_blind and has("acknowledgements")
  let notes=(if fund{[基金项目：#g("funding")]},if ack{[致谢：#s("acknowledgements")]}).filter(x=>x!=none)
  let has-star=notes.len()>0
  let fn-number(n)=numbering("①",calc.max(1,n - int(has-star)))
  set footnote(numbering:fn-number)
  set footnote.entry(separator:line(length:100%,stroke:.4pt),gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:zh-serif,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  v(64pt,weak:false)
  full([#meta.title#if has-star{footnote(numbering:_=>[\*],notes.join(linebreak()))}],sz:19.6pt,gap:8pt)
  if g("subtitle")!=""{full([——#g("subtitle")],font:zh-kai,sz:13.69pt,gap:6pt)}
  if authors.len()>0{
    v(31.5pt)
    pad(right:44pt,full(authors.map(a=>a.name).join("，"),font:zh-kai,sz:13.69pt,where:right,gap:5pt))
  }
  v(if authors.len()>0{32pt}else{22pt})
  let field(l,c)=if c not in (none,[], ""){
    block(width:100%,above:0pt,below:0pt,{
      set par(first-line-indent:(amount:2em,all:true),leading:4.4pt,spacing:4.4pt,justify:true)
      [#text(font:zh-sans,weight:"bold")[#l]#c]
    })
  }
  let private=not meta.is_blind
  let bio=if private and g("author_bio")!=""{g("author_bio")}
    else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}]).join("；")}
  if (has("abstract") or meta.keywords_list.len()>0 or
      (private and (bio not in (none,[], "") or g("contact")!="")) or
      g("classification")!="" or g("document_code")!="" or g("article_number")!=""){
    pad(left:22pt,right:22pt,{
      set text(font:zh-kai,size:9.31pt,top-edge:9.31pt,bottom-edge:0pt)
      if has("abstract"){field([【摘　要】],s("abstract"));v(4.4pt)}
      if meta.keywords_list.len()>0{field([【关键词】],meta.keywords_list.join("；"));v(4.4pt)}
      let fields=(("中图分类号",g("classification")),("文献识别码",g("document_code")),("文章编号",g("article_number")))
        .filter(x=>x.at(1)!="")
      if fields.len()>0{
        field([],fields.map(x=>[#text(font:zh-sans,weight:"bold")[【#x.at(0)】]#x.at(1)]).join("　"))
        v(4.4pt)
      }
      if private{
        if bio not in (none,[], ""){field([【作　者】],bio);v(4.4pt)}
        if g("contact")!=""{field([【联系方式】],g("contact"));v(4.4pt)}
        let mail=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name：#a.email])
        if mail.len()>0{field([【电子邮箱】],mail.join("；"))}
      }
    })
    v(pitch)
  }
  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{section(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:pitch,below:pitch,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if h.level==1{align(center,text(font:zh-kai,size:13.69pt,top-edge:13.69pt,bottom-edge:0pt,[#n#h.body]))}
      else{pad(left:2em,text(font:zh-kai,size:size,[#n#h.body]))}
    })
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9.31pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:9.31pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,
      pad(left:2em,text(font:zh-sans,size:10.29pt,weight:"bold")[参考文献：]))
    render-bib(s("bibliography"),size:8.5pt,leading:4pt,hanging-indent:1em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    set text(font:latin-serif,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
    if g("title_en")!=""{full(upper(g("title_en")),font:latin-serif,sz:13.69pt,weight:"bold",where:center)}
    let en-names=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>a.name_en).join(", ")
    if en-names!=""{full(en-names,font:latin-serif,sz:13.69pt,weight:"bold",where:center)}
    if has("abstract-en"){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
  }
}
