#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ],())
  let width=186mm - 61mm
  let fs=9.7pt
  let pitch=15.8pt
  let lead=pitch - fs
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else if n<=35 and n>=21{str.from-unicode(12860+n)}else if n<=50 and n>=36{str.from-unicode(12941+n)}else{numbering("(1)",n)}
  let author-note=named and (authors.len()>0 or has(g("funding")) or has(g("author_profile")))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:fs,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,align(where,{
    set text(size:size,font:font,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c
  }))
  let running=if has(g("running_title")){g("running_title")}else{meta.title}
  let short=if running.clusters().len()>28{short-word(running,27,suffix:"…")}else{running}
  let year=if has(g("year")){[ #g("year") 年]}else{[]}
  let vol-issue=if has(g("volume")) and has(g("issue")){[第 #g("volume") 卷第 #g("issue") 期]}else{[]}
  set page(width:186mm,height:261mm,margin:(x:30.5mm,top:103.6pt,bottom:60.4pt),header-ascent:13.5%,
    header:context{
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
      set text(size:8.2pt,top-edge:1em,bottom-edge:0pt)
      let no=counter(page).get().first()
      if no==1{
        grid(columns:(1fr,auto,1fr),align:(left,center,right),row-gutter:5.9pt,
          vol-issue,text(font:zh-sans,[北京大学教育评论]),if has(g("volume")) and has(g("issue")){[Vol. #g("volume"), No. #g("issue")]}else{[]},
          if has(g("year")) and has(g("month")){[#g("year") 年 #g("month") 月]}else{year},text(font:latin-serif,[Peking University Education Review]),
          if has(g("month_en")) and has(g("year")){[#g("month_en") #g("year")]}else{[]})
      }else if calc.odd(no){
        grid(columns:(1fr,auto,1fr),align:(left,center,right), if has(g("issue")){[第 #g("issue") 期]}else{[]},text(size:7.3pt,short),text(size:9.7pt,str(no)))
      }else{
        grid(columns:(1fr,auto,1fr),align:(left,center,right),text(size:9.7pt,str(no)),text(font:zh-sans,[北京大学教育评论]),year)
      }
      v(if no==1{9pt}else{4.5pt})
      line(length:100%,stroke:.33pt)
    })
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  })
  show heading:set block(sticky:true,above:7pt,below:7pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(font:zh-kai,size:11.2pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-sans,size:11.2pt,weight:"bold")
  show heading.where(level:2):h=>pad(left:2em,h)
  show heading.where(level:3):set text(font:zh-serif,size:fs,weight:"bold")
  // The first author/funding note has its own marker ①; explanatory notes
  // begin again at ① on their calls' page, including continued note bodies.
  set footnote.entry(separator:line(length:33%,stroke:.33pt),gap:2pt,clearance:10pt)
  show footnote.entry:set text(size:7.3pt,font:zh-serif,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch*.5,below:pitch*.5)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:zh-sans,size:8.25pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    c
  }))
  set figure.caption(separator:h(.7em))
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.33pt}else{none}))
    show table:set text(size:8.25pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let id=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("puer-table-start-"+str(id))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here().page()>first.page
        let title=block(width:tw,above:0pt,below:0pt,align(right,text(font:zh-serif,size:8.25pt)[（续表）]))
        let extra=if continued{measure(title,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(title))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.76pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(width:100%,above:7pt,below:7pt,breakable:true,{
        block(width:100%,sticky:true,above:0pt,below:4pt,[#metadata(none)#start#f.caption])
        set align(center)
        show block:set block(breakable:true)
        f.body
      })
    }
  }
  v(30.2pt)
  {
    set text(font:zh-serif,size:17.4pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6.3pt,spacing:6.3pt,justify:false)
    block(width:100%,sticky:true,above:0pt,below:if has(g("subtitle")){11.6pt}else{23.1pt},align(center,meta.title))
    if has(g("subtitle")){row([———#g("subtitle")],size:13.1pt,where:center,below:22.8pt)}
  }
  if named and (authors.len()>0 or author-note){
    row(size:13.1pt,font:zh-kai,where:center,below:6.3pt,[
      #authors.map(a=>a.name).join("　　")#if author-note{
        footnote({
          if authors.len()>0 or has(g("author_profile")){
            [#strong[作者简介：]]
            for (i,a) in authors.enumerate(){
              let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
              let bio=a.at("biography",default:"")
              let email=a.at("email",default:"")
              if i>0{linebreak()}
              (a.name,..units,bio,email).filter(has).join("，")
              if a.at("corresponding",default:false){[，本文通信作者。]}
            }
            if has(g("author_profile")){linebreak();g("author_profile")}
            parbreak()
          }
          if has(g("funding")){[#strong[基金项目：]#g("funding")]}
        })
      }
    ])
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
    for u in units{row([（#u）],size:9.7pt,font:zh-kai,where:center,below:2pt)}
  }
  v(37.1pt)
  pad(x:10.8pt,{
    set text(size:8.25pt,font:zh-kai,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.98pt,spacing:5.98pt,justify:true)
    if has(s("abstract")){[#h(2em)#text(font:zh-sans,[摘　要])　#s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#h(2em)#text(font:zh-sans,[关键词])　#meta.keywords_list.join("；")];parbreak()}
    let codes=()
    if has(g("clc")){codes.push([#text(font:zh-sans,[中图分类号：])#g("clc")])}
    if has(g("document_code")){codes.push([#text(font:zh-sans,[文献标识码：])#g("document_code")])}
    if has(g("article_number")){codes.push([#text(font:zh-sans,[文章编号：])#g("article_number")])}
    if codes.len()>0{[#h(2em)#text(font:zh-serif,codes.join("　"))];parbreak()}
    if has(g("doi")){[#h(2em)#text(font:latin-serif,[#strong[DOI:] #g("doi")])];parbreak()}
  })
  v(12pt)
  s("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(width:100%,above:8pt,below:6pt,sticky:true,text(font:zh-sans,size:8.25pt,weight:"bold",[参考文献]))
    let manual=(slots.at("bib_manual", default: none))
    if has(manual){
      set par(hanging-indent:25.5pt,first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(manual,size:8.25pt,leading:6pt,entry-spacing:6pt,hanging-indent:25.5pt)
    }
    if slots.bib_entries.len()>0{
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:8.25pt,leading:6pt,entry-spacing:6pt,hanging-indent:25.5pt)
    }
  }
  // The official issue publishes English bibliographic metadata separately.
  // Retain user-supplied English material rather than silently discarding it.
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    v(pitch)
    {
      set text(font:latin-serif,size:9.7pt,lang:"en",top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt,justify:true)
      if has(g("title_en")){row(g("title_en"),size:13pt,font:latin-serif,weight:"bold",where:center,below:6pt)}
      let ns=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if ns.len()>0{row(ns.join(", "),font:latin-serif,where:center,below:3pt)}
      if has(s("abstract-en")){[#strong[Abstract:] #s("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join("; ")]}
    }
  }
}
