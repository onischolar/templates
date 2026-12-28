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
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let a=if meta.is_blind{()}else{meta.authors}
  let au=a.map(x=>x.affiliation_list).flatten()
  let units=au.map(u=>u.name).filter(ok).dedup()
  let trans(u)=au.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=a.map(x=>{
    let name=x.at(if en{"name_en"}else{"name"},default:"")
    let ids=x.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or trans(u)!=none)).dedup().map(num)
    if ok(name){[#name#if en and units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"　"})
  let addresses(en:false)=units.filter(u=>not en or trans(u)!=none).map(u=>{
    let label=if en{trans(u).name_en}else{u}
    let who=a.filter(x=>x.affiliation_list.any(v=>v.name==u)).map(x=>x.name)
    if en{[#if units.len()>1{super(num(u))}#label]}
    else{[#label#if who.len()>0{[（#who.join("，")）]}]}
  }).join(if en{"; "}else{"；"})
  let row(c,size:10pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false,style:"normal")=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>14pt{7pt}else{5pt},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(width:216mm,height:301mm,margin:(x:19mm,top:38mm,bottom:27mm),columns:2,
    numbering:"1",number-align:center+bottom)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let cats=(clinical:"临床研究",basic:"基础研究",review:"综述",case:"病例报道",short:"短篇报道",other:"")
  place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,{
    if ok(cats.at(g("article_type"),default:"")){row([· #cats.at(g("article_type")) ·],size:17pt,pos:right,sticky:true)}
    row(meta.title,size:21pt,pos:center,above:7pt,below:13pt,sticky:true)
    row(names(),size:10pt,font:zh-kai,pos:center,below:12pt)
    pad(x:13mm,{
      if ok(s("abstract")){row([#strong[【摘要】] #s("abstract")],size:9pt)}
      if meta.keywords_list.len()>0{row([#strong[【关键词】] #meta.keywords_list.join("；")],size:9pt)}
      row(g("title_en"),size:11pt,font:latin-serif,weight:"bold",pos:center,above:15pt,sticky:true)
      row(names(en:true),size:10pt,font:latin-serif,pos:center,sticky:true)
      row(addresses(en:true),size:9pt,font:latin-serif,pos:center,style:"italic")
      if ok(g("corresponding_en")){row([Corresponding author: #g("corresponding_en")],size:9pt,font:latin-serif,style:"italic")}
      if ok(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],size:9pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words] #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
      if not meta.is_blind and ok(g("funding_en")){row([Supported by #g("funding_en")],size:9pt,font:latin-serif)}
    })
  }))
  if not meta.is_blind and a.len()>0{
    let note={
      if ok(g("funding")){row([基金项目：#g("funding")],size:8pt)}
      if units.len()>0{row([作者单位：#addresses()],size:8pt)}
      let mail=a.map(x=>x.at("email",default:"")).filter(ok).dedup().join("；")
      let contact=if ok(g("corresponding")){g("corresponding")}else{mail}
      if ok(contact){row([通信作者：#contact],size:8pt)}
      if ok(g("bio")){row([作者简介：#g("bio")],size:8pt)}
    }
    if ok(note){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);note
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show figure.caption:set align(left)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and ok(s("acknowledgements")){row([致谢],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(g("conflicts")){row([Competing interests],font:latin-serif,weight:"bold",above:6pt,sticky:true);row(g("conflicts"),font:latin-serif)}
  if not meta.is_blind and ok(g("contribution")){row([Author contributions],font:latin-serif,weight:"bold",above:6pt,sticky:true);row(g("contribution"),font:latin-serif)}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参 考 文 献],size:9pt,font:zh-strong,pos:center,above:10pt,below:8pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:5.5pt,hanging-indent:1.5em)
  }
}
