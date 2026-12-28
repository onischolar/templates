
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:[])!=[]
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let au(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation"{"name"}else{"name_en"},default:""))
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let circle-number(n)=if n<=20{str.from-unicode(0x245f+n)}else if n<=35{str.from-unicode(0x324f+n - 19)}else if n<=50{str.from-unicode(0x32b0+n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:21pt,all:true))
  show regex("[!-~]{50,}"):it=>it.text.clusters().chunks(11).map(x=>x.join()).join(sym.zws)
  let row(body,font:serif,size:10.5pt,weight:"regular",alignment:left,above:0pt,below:0pt)=align(alignment,block(above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
    body
  }))
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let figure-setup(body)={
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    set figure.caption(separator:h(1em))
    show figure.caption:set align(center)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:4pt)
    body
  }
  set page(paper:"a4",margin:25.4mm,numbering:none,header:none,footer:none)
  set footnote.entry(separator:[])
  let funding-note-mark(n)="*"
  show footnote.entry:it=>{
    if it.note.numbering==funding-note-mark {
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      it
    }
  }
  let project=if named{get("funding")}else{""}
  row([#meta.title#if project!=""{footnote(project,numbering:funding-note-mark)}],font:sans,weight:"bold",size:15pt,alignment:center)
  if get("subtitle")!=""{row([——#get("subtitle")],font:sans,size:12pt,alignment:center)}
  if get("title_en")!=""{row(get("title_en"),font:latin-serif,size:12pt,weight:"bold",alignment:center,above:4pt)}
  if get("subtitle_en")!=""{row([—#get("subtitle_en")],font:latin-serif,alignment:center)}
  if authors.len()>0{
    let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
    let n(a)=au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
    row(authors.map(a=>[#a.name#if n(a)!=""{super(n(a))}]).join("　"),alignment:center,above:4pt)
    let en=authors.filter(a=>a.at("name_en",default:"")!="")
    if en.len()>0{row(en.map(a=>[#a.name_en#if n(a)!=""{super(n(a))}]).join(", "),font:latin-serif,alignment:center)}
    for (i,u) in units.enumerate(){row([#(i+1). #u],size:9pt,alignment:center)}
    for (i,u) in units.enumerate(){
      let place=authors.map(a=>{
        let j=au(a,"affiliation").position(x=>x==u)
        if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
      }).find(x=>x!="")
      if place!=none{row([#(i+1). #place],font:latin-serif,size:9pt,alignment:center)}
    }
    if has("author-note"){row(slots.at("author-note"),size:9pt)}
    if has("biography"){row(slots.biography,size:9pt)}
  }
  if has("abstract"){row([*摘要：*#slots.abstract],above:4pt)}
  if meta.keywords_list.len()>0{row([*关键词：*#meta.keywords_list.join("；")])}
  if has("abstract-en"){row([*Abstract:* #slots.at("abstract-en")],font:latin-serif,above:4pt)}
  if meta.keywords_en_list.len()>0{row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("(一)",i)}else if n.len()==3{numbering("1.",i)}else{numbering("1)",i)}
  })
  show heading:it=>context{
    let level=it.level
    let pre=if it.numbering==none or plain(it.body).match(regex(if level==1{"^[一二三四五六七八九十百]+[、．.]"}else if level==2{"^[（(][一二三四五六七八九十百]+[）)]"}else if level==3{"^[0-9]+[.．]"}else{"^[（(]?[0-9]+[)）]"}))!=none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(sticky:true,above:4pt,below:4pt,width:100%,row([#if level>1{h(21pt)}#pre#it.body],alignment:if level==1{center}else{left},font:if level<=2{kai}else{serif},size:if level==1{14pt}else if level==2{12pt}else{10.5pt}))
  }
  show figure.where(kind:table):set figure(numbering:"一")
  set table(inset:3pt,stroke:.55pt)
  set math.equation(numbering:"(1)")
  let notes=<oe-note>
  let ctr=counter("oe-note")
  let body-with-notes(body)={
    show footnote:f=>context{
      ctr.step()
      context{
        let n=ctr.get().first()
        let here=label("oe-note-mark-"+str(n))
        [#metadata((number:n,body:f.body))#notes#metadata(n)#here#link(label("oe-note-"+str(n)),super(circle-number(n)))]
      }
    }
    figure-setup(body)
  }
  body-with-notes(slots.body)
  if has("appendix"){
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    body-with-notes(app)
  }
  if named and has("acknowledgements"){row(slots.acknowledgements,size:9pt,above:4pt)}
  context{
    let items=query(notes).map(e=>e.value)
    if items.len()>0{
      row([注释],font:kai,size:14pt,alignment:center,above:4pt)
      for e in items{
        row([#link(label("oe-note-mark-"+str(e.number)),circle-number(e.number))#h(.4em)#e.body#label("oe-note-"+str(e.number))],size:9pt)
      }
    }
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    row([参考文献],font:kai,size:14pt,alignment:center,above:4pt)
    let refs=slots.bib_entries.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]],))
    render-bib(slots.at("bib_manual", default: none)+oni-bib-default(mode:"hanging",entries:refs),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
