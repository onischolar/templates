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
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  show footnote.entry:_=>[]
  set footnote.entry(separator:none)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let pitch=14.7pt
  let lead=pitch - 10.5pt
  let width=159.2mm
  let row(c,where:left,size:10.5pt,font:face,weight:"regular",gap:lead)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
      align(where,c)
    })
  }
  let heading-row(c)=block(width:100%,sticky:true,above:pitch,below:lead,text(c,font:zh-sans,weight:"bold"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",header:none,footer-descent:12mm)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[#a.first().]}else{a.map(str).join(".")}})
  show heading:it=>context{
    let no=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    heading-row([#no#if no!=[]{h(.5em)}#it.body])
  }
  row(meta.title,where:center,size:18pt,font:zh-kai,weight:"regular",gap:9pt)
  if g("subtitle")!=""{row([——#g("subtitle")],where:center,size:14pt,font:zh-kai,gap:6pt)}
  if has("abstract"){row([#strong[提要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("、")])}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,{
    set text(font:face,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(if c.kind==table{left}else{center},c)
  })
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.5pt}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if t.func()!=table or f.caption==none {f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("fltr-table-start-"+str(no))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let here-pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here-pos.page>first.page
        let title=block(width:tw,sticky:true,above:0pt,below:4pt,align(left,text([表#no.（续）],font:face,size:9pt)))
        let extra=if continued{measure(title,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(title))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.75pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(width:100%,breakable:true,above:pitch,below:pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
    }
  }
  // The journal collects ordinary explanatory notes after the text.
  show footnote:n=>context{
    let i=query(selector(<fltr-note>).before(here(),inclusive:false)).len()+1
    [#metadata(n.body)<fltr-note>#super(link(label("fltr-note-"+str(i)),str(i)))]
  }
  s("body")
  context{
    let notes=query(<fltr-note>)
    if notes.len()>0{
      heading-row([附注])
      for (i,n) in notes.enumerate(){
        block(width:100%,above:lead,below:lead,breakable:true,{
          set par(first-line-indent:0pt,hanging-indent:1.6em,justify:true)
          [#link(n.location(),str(i+1))#h(.5em)#n.value#label("fltr-note-"+str(i+1))]
        })
      }
    }
  }
  if has("bibliography") or slots.bib_entries.len()>0{
    heading-row([参考文献])
    render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead,hanging-indent:21pt)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    row(g("title_en"),where:center,size:14pt,font:latin-serif,weight:"bold",gap:8pt)
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has("appendix"){
    pagebreak(weak:true)
    render-appendix(s("appendix"))
  }
  if authors.len()>0{
    pagebreak(weak:true)
    row([作者信息],where:center,size:14pt,font:zh-sans,weight:"bold",gap:8pt)
    let addr=g("postal_addresses").split("\n")
    let phones=g("phones").split("\n")
    for (i,a) in authors.enumerate(){
      let zh=a.affiliation_list.map(u=>u.name).dedup()
      let en=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(v=>v not in (none,"")).dedup()
      let email=a.at("email",default:"")
      row([#strong[姓名：]#a.name#if a.at("name_en",default:"") not in (none,""){[（#a.name_en）]}])
      if zh.len()>0{row([#strong[单位：]#zh.join("；")])}
      if en.len()>0{row([#strong[Affiliation: ]#en.join("; ")],font:latin-serif)}
      if addr.at(i,default:"")!=""{row([#strong[通讯地址：]#addr.at(i)])}
      if phones.at(i,default:"")!=""{row([#strong[电话：]#phones.at(i)])}
      if email not in (none,""){row([#strong[Email：]#email])}
      v(lead)
    }
    if g("funding")!=""{row([#strong[基金资助：]#g("funding")])}
    if has("acknowledgements"){row([#strong[致谢：]#s("acknowledgements")])}
  }
}
