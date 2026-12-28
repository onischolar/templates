#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:none) not in (none,[])
  let get(k)=meta.at(k,default:"")
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let units-of(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="")
  let own(a)=units-of(a).map(u=>u.name).dedup()
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))

  let first-note=if not named{[]}else{
    let f=get("funding")
    let c=get("corresponding_note")
    let arr=authors.filter(a=>a.at("corresponding",default:false))
    if f!=""{[基金项目：#f]}
    if c!="" or arr.len()>0{
      if f!=""{linebreak()}
      let from-meta=arr.map(a=>{
        let aff=own(a).join("；")
        let pos=a.at("position",default:a.at("academic_title",default:""))
        let degree=a.at("degree",default:"")
        let mail=a.at("email",default:"")
        [#a.name#if aff!=""{[，#aff]}#if pos!=""{[，#pos]}#if degree!=""{[，#degree]}#if mail!=""{[，#link("mailto:"+mail,mail)]}]
      }).join("；")
      [通讯作者：#if c!=""{c}else{from-meta}]
    }
  }
  let fund-marker(n)=""
  let circle-number(n)=if n <= 20 {str.from-unicode(0x245f + n)}else if n <= 35 {str.from-unicode(0x3250 + n - 20)}else if n<=50{str.from-unicode(0x32b0 + n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set footnote(numbering:n=>{
    let offset=if named and first-note not in (none,[]) {1} else {0}
    circle-number(calc.max(1,n - offset))
  })
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  set heading(numbering:"1.1")
  show heading:it=>context{
    let n=counter(heading).at(it.location())
    let level=it.level
    let pre=if it.numbering==none or plain(it.body).match(regex("^(?:[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+|[（(][0-9]+[）)])"))!=none{[]}else if level>3{[#numbering("（1）",n.last())#h(.35em)]}else{[#numbering(it.numbering,..n)#h(.55em)]}
    let size=if level==1{13pt}else if level==2{12pt}else{10.5pt}
    printed(pre+it.body,font:if level>3{serif}else{sans},size:size,weight:if level>3{"regular"}else{"bold"},above:6pt,below:6pt,keep:true)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:(x:4pt,y:3pt),stroke:none)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let records=authors.map(units-of).flatten()
  let units=records.map(u=>u.name).dedup()
  let affiliation-numbers(a)=if units.len() < 2{""}else{own(a).map(u=>str(units.position(x=>x==u)+1)).join(",")}
  let people(english:false)={
    let key=if english{"name_en"}else{"name"}
    let name(a)=if not english{a.name}else if a.at("family_en",default:"")!=""{upper(a.family_en)+" "+a.at("given_en",default:"")}else{
      let words=a.at("name_en",default:"").split(" ")
      ((upper(words.first(default:"")),)+words.slice(1)).join(" ")
    }
    let displayed=authors.filter(a=>name(a)!="")
    if displayed.len()>0{
      printed(displayed.map(a=>[#name(a)#if affiliation-numbers(a) not in (none,""){super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,below:4pt)
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{records.filter(x=>x.name==u and x.at("name_en",default:"")!="").map(x=>x.name_en).first(default:none)}
        if v!=none{ printed([#if units.len()>1{[#(i+1). #h(.25em)]}#v],font:if english{latin-serif}else{serif},size:10.5pt,place:center) }
      }
    }
  }

  printed([#meta.title#if first-note not in (none,[]){footnote(first-note,numbering:fund-marker)}],font:sans,size:16pt,weight:"bold",place:center,below:6pt,keep:true)
  if get("subtitle")!=""{printed([——#get("subtitle")],place:center,below:4pt)}
  people()

  if has("abstract"){printed([*摘要：*#slots.abstract],size:10.5pt,above:6pt)}
  if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:10.5pt,below:6pt)}

  slots.body
  if named and has("acknowledgements"){printed(slots.acknowledgements,size:10.5pt,above:6pt)}

  if slots.at("bibliography",default:none) not in (none,[]) {
    printed([参考文献],font:sans,size:12pt,weight:"bold",above:6pt,below:4pt,keep:true)
    slots.at("bib_manual", default: none)
    let entries=slots.at("bib_entries",default:())
    let ordered=entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh")
    if ordered.len()>0 {
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:21pt,leading:5pt,entry-spacing:5pt)
    }
  }

  if get("title_en")=="" and get("subtitle_en")=="" and authors.any(a=>a.at("name_en",default:"")!="" or a.at("family_en",default:"")!=""){v(9pt)}
  if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,place:center)}
  people(english:true)
  if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,above:4pt)}
  if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}

  if has("appendix"){render-appendix(slots.appendix)}
  if has("research-materials"){printed([研究材料],font:sans,weight:"bold",above:6pt,keep:true);slots.at("research-materials")}
}
