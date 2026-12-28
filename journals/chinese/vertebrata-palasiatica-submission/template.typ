#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc, appendix-label: "附录") = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { appendix-label + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: text(appendix-label))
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
  show: oni-academic-defaults
  let en=meta.lang_code=="en"
  show: oni-figures.with(translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Table])})
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let en-unit(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,english:false)=a.affiliation_list.filter(u=>has(u.name) and (not english or en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(english:false)=authors.map(a=>{
    let name=a.at(if english{"name_en"}else{"name"},default:"")
    if english and en and not has(name){name=a.name}
    if has(name){
      [#name#if ids(a,english:english).len()>0{super(ids(a,english:english).join(","))}]
    }
  }).filter(has).join([　])
  let addresses(english:false)=units.enumerate().filter(((i,u))=>not english or en or en-unit(u)!=none).map(((i,u))=>[
    (#(i+1) #if english and en-unit(u)!=none{en-unit(u).name_en}else{u.name})
  ]).join(linebreak())
  let notes=()
  if authors.len()>0{
    if has(get("funding")){notes.push(get("funding"))}
    if has(get("received")){notes.push([#if en{[Received: ]}else{[收稿日期：]}#get("received")])}
    if has(get("contact")){notes.push([#if en{[Correspondence: ]}else{[通信信息：]}#get("contact")])}
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　#a.email])}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:35mm,y:43.5mm),numbering:"1",number-align:center+bottom)
  set text(font:if en{latin-serif}else{zh-serif},size:10.5pt,lang:if en{"en"}else{"zh"},top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.8pt,spacing:4.8pt,justify:true)
  set footnote.entry(separator:line(length:32%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  let row(c,fs:9pt,face:zh-serif,where:left,weight:"regular",gap:3pt,pitch:13pt,inset:0pt)=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front-title(t,english:false,primary:false)=row([
    #t
    #if primary and notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()))}
  ],fs:if english{16pt}else{14pt},face:if english{latin-serif}else{zh-strong},where:center,weight:if english{"bold"}else{"regular"},gap:8pt,pitch:if english{21pt}else{21pt})
  let author-lines(english:false)={
    if has(names(english:english)){row(names(english:english),fs:if english{11pt}else{10.5pt},face:if english{latin-serif}else{zh-fangsong},where:center,pitch:15pt)}
    if has(addresses(english:english)){row(align(center,block(width:auto,align(left,addresses(english:english)))),fs:8pt,face:if english{latin-serif}else{zh-serif},where:center,pitch:11pt)}
  }
  let primary=slot("abstract")
  let second=slot("abstract-en")
  let english=if en and not has(second){primary}else{second}
  let chinese=if en and not has(second){none}else{primary}
  let kw-en=if en and meta.keywords_en_list.len()==0{meta.keywords_list}else{meta.keywords_en_list}
  let kw-zh=if en and meta.keywords_en_list.len()==0{()}else{meta.keywords_list}
  let info(english-side:false)={
    if english-side{
      if has(english){row([#strong[Abstract]　#english],face:latin-serif,inset:8mm)}
      if kw-en.len()>0{row([#strong[Key words]　#kw-en.join(", ")],face:latin-serif,inset:8mm)}
    }else{
      if has(chinese){row([#text(font:zh-strong)[摘要：]#chinese],inset:8mm)}
      if kw-zh.len()>0{row([#text(font:zh-strong)[关键词：]#kw-zh.join("，")],inset:8mm)}
    }
  }
  front-title(meta.title,english:en,primary:true)
  if notes.len()>0{counter(footnote).update(0)}
  author-lines(english:en)
  info(english-side:en)
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"regular",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:4.8pt,justify:false)
  show heading:set block(above:4.8pt,below:4.8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:if en{latin-serif}else{zh-serif},size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:4.8pt,below:4.8pt)
  set table(align:left+top)
  show table.cell:set text(font:if en{latin-serif}else{zh-serif},size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){render-appendix(slot("appendix"), appendix-label: if en{"Appendix"}else{"附录"})}
  if not meta.is_blind and has(slot("acknowledgements")){
    row([#strong[#if en{[Acknowledgements]}else{[致谢]}]　#slot("acknowledgements")],fs:10.5pt,face:if en{latin-serif}else{zh-serif},pitch:15.3pt)
  }
  if en{
    if has(get("title_zh")){front-title(get("title_zh"));author-lines()}
    info()
  }else{
    if has(get("title_en")){front-title(get("title_en"),english:true);author-lines(english:true)}
    info(english-side:true)
  }
  if (("classification","document_code","article_number").any(k=>has(get(k)))){
    row([
      #if has(get("classification")){[中图法分类号：#get("classification")　]}
      #if has(get("document_code")){[文献标识码：#get("document_code")　]}
      #if has(get("article_number")){[文章编号：#get("article_number")]}
    ],inset:8mm)
  }
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,sticky:true,above:7pt,below:5pt,align(center,text(font:latin-serif,size:10.5pt,weight:"bold")[References]))
    set text(font:latin-serif,lang:"en")
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:8pt,top-edge:8pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:3pt,spacing:3pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:8pt,leading:3pt,hanging-indent:2em)}
  }
}
