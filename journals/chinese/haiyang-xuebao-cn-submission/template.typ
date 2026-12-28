#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let aa = if named {meta.authors}else{()}
  let get(k) = meta.at(k,default:none)
  let slot(k) = slots.at(k,default:none)
  let has(c) = c not in (none,"",[],[ ])
  let raw-units=aa.map(a=>a.affiliation_list).flatten()
  let units=raw-units.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let hit=raw-units.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if hit!=none{hit.name_en}
  }
  let person(a,en:false)={
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(q=>q==u)+1))
    let n=if en{a.name_en}else{a.name}
    let idx=if units.len()>1{nums.join(",")}else{""}
    let mark=idx + if a.at("corresponding",default:false){"*"}else{""}
    [#n#if has(mark){super(mark)}]
  }
  let full(c,font:zh-serif,size:10pt,baseline:16pt,weight:"regular",where:left,
    above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:baseline - size,spacing:baseline - size,justify:where==left)
      align(where,c)
    })
  let article=if meta.title.clusters().len()>32{meta.title.clusters().slice(0,31).join()+"…"}else{meta.title}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:57pt,top:79pt,bottom:58pt),columns:2,
    header-ascent:40%,header:context{
      let n=counter(page).get().first()
      if n>1{
        set text(font:zh-serif,size:8pt)
        set par(first-line-indent:0pt)
        grid(columns:(1fr,6fr,1fr),align:(left,center,right),
          if calc.even(n){str(n)}else{if has(get("issue")){[#get("issue")期]}else{[]}},
          if calc.odd(n){if aa.len()>0{[#aa.first().name#if aa.len()>1{[等]}：#article]}else{article}}else{[海洋学报]},
          if calc.odd(n){str(n)}else{if has(get("volume")){[#get("volume")卷]}else{[]}})
        line(length:100%,stroke:.4pt)
      }
    })
  set columns(gutter:17pt)
  set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:5.9pt,spacing:5.9pt,justify:true)
  let front={
    set par(first-line-indent:0pt)
    grid(columns:(1fr,2.2fr,1fr),align:(left,center,right),row-gutter:3pt,
      text(size:8.5pt,if has(get("volume")) and has(get("issue")){[第#get("volume")卷　第#get("issue")期]}else{[]}),
      text(font:zh-serif,size:12pt,[海　洋　学　报]),
      text(font:latin-serif,size:8.5pt,if has(get("volume")) and has(get("issue")){[Vol. #get("volume") No. #get("issue")]}else{[]}),
      text(size:8.5pt,if has(get("year")) and has(get("month")){[#get("year")年#get("month")月]}else{[]}),
      text(font:latin-serif,size:10pt,[Haiyang Xuebao]),
      text(font:latin-serif,size:8.5pt,if has(get("year")){get("year")}else{[]}))
    line(length:100%,stroke:.55pt)
    if named {
      if has(get("citation_cn")){full(get("citation_cn"),size:8pt,baseline:11pt,above:5pt)}
      if has(get("citation_en")){full(get("citation_en"),font:latin-serif,size:8pt,baseline:11pt)}
    }
    full(meta.title,font:zh-strong,size:20pt,baseline:26pt,where:center,above:22pt,below:16pt,sticky:true)
    if aa.len()>0{
      full(aa.map(a=>person(a)).join("，"),font:zh-fangsong,size:13pt,baseline:19pt,
        where:center,below:9pt,sticky:true)
    }
    if units.len()>0{
      full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],
        size:8.5pt,baseline:14pt,where:center,below:13pt,sticky:true)
    }
    pad(x:17pt,{
      if has(slot("abstract")){
        full([#text(font:zh-strong)[摘要：]#slot("abstract")],font:zh-fangsong,size:10pt,baseline:15.7pt)
      }
      if meta.keywords_list.len()>0{
        full([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],
          font:zh-fangsong,size:10pt,baseline:15.7pt,above:3pt)
      }
      let marks=(
        if has(get("clc")){[#strong[中图分类号：]#get("clc")]}else{[]},
        if has(get("document_code")){[#strong[文献标志码：]#get("document_code")]}else{[]},
        if has(get("article_number")){[#strong[文章编号：]#get("article_number")]}else{[]}).filter(has)
      if marks.len()>0{full(marks.join([　]),size:8pt,baseline:12pt,above:4pt)}
    })
  }
  place(top,scope:"parent",float:true,clearance:20pt,front)
  let info=(
    if has(get("received")) or has(get("revised")){[
      #if has(get("received")){[收稿日期：#get("received")。]}
      #if has(get("revised")){[修订日期：#get("revised")。]}
    ]}else{[]},
    if named and has(get("funding")){[#strong[基金项目：]#get("funding")]}else{[]},
    if named and has(get("author_bio")){[#strong[作者简介：]#get("author_bio")]}else{[]},
    if named and has(get("correspondence")){[#strong[\* 通信作者：]#get("correspondence")]}else{[]}
  ).filter(has)
  if info.len()>0{
    place(bottom,scope:"parent",float:true,clearance:9pt,{
      line(length:32%,stroke:.45pt)
      for t in info{full(t,size:7.5pt,baseline:12pt)}
    })
  }
  set footnote.entry(clearance:13pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len() < 4 {numbering("1.1",..nums)}else{numbering("（1）",nums.last())}
  })
  show heading:set text(font:zh-strong,size:10pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  let en-caption(f,tail,word)={
    let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
    show block:b=>if b.body.func()!=align {
      align(center,text(font:latin-serif,size:8pt,[#word #num #b.body]))
    }
    tail
  }
  let figure-note(tail)={
    show block:b=>if b.body.func()==align{b}
    tail
  }
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or parts.len() < 2 {f}else{
      let tail=parts.slice(1).join()
      let content={
        block(width:100%,sticky:true,above:6pt,below:5pt,align(center,parts.first()))
        f.caption
        en-caption(f,tail,[Fig.])
        figure-note(tail)
      }
      if f.scope=="parent" and f.placement!=none{
        place(f.placement,scope:"parent",float:true,clearance:8pt,content)
      }else{place.flush();content}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      let content={
        block(width:100%,sticky:true,above:7pt,below:6pt,{
          f.caption
          en-caption(f,tail,[Tab.])
        })
        align(center,t)
        figure-note(tail)
      }
      if f.scope=="parent" and f.placement!=none{
        place(f.placement,scope:"parent",float:true,clearance:8pt,content)
      }else{place.flush();show block:set block(breakable:true);content}
    }
  }
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
    app
  }
  if named and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  place.flush()
  let has-tail=has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0
  if has(slot("bibliography")) or has-tail{
    set page(columns:1)
    if has(slot("bibliography")){
      full([参考文献：],font:zh-strong,size:10pt,sticky:true,below:4pt)
      if has(get("translated_refs")) and slots.bib_entries.len()>0{
        let translations=(:)
        for ln in get("translated_refs").split("\n"){
          let p=ln.split("=")
          if p.len()>1 and p.first()!=""{translations.insert(p.first(),p.slice(1).join("="))}
        }
        let entries=slots.bib_entries.map(e=>{
          let tr=translations.at(e.key,default:none)
          if has(tr){e.body=[#e.body#linebreak()#text(font:latin-serif,tr)]}
          e
        })
        let manual=slots.at("bib_manual",default:none)
        if has(manual){render-bib(manual,size:8.5pt,leading:4pt)}
        render-bib(oni-bib-default(entries:entries),size:8.5pt,leading:4pt)
      }else{render-bib(slot("bibliography"),size:8.5pt,leading:4pt)}
    }
    if has-tail{
      if has(get("title_en")){
        full(get("title_en"),font:latin-serif,size:16pt,baseline:22pt,weight:"bold",where:center,
          above:20pt,below:12pt,sticky:true)
      }
      let ena=aa.filter(a=>has(a.at("name_en",default:none)))
      if ena.len()>0{full(ena.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:10pt,baseline:15pt,where:center,below:8pt)}
      let translated=units.enumerate().filter(((i,u))=>has(en-unit(u)))
      if translated.len()>0{
        full([(#translated.map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join("; "))],
          font:latin-serif,size:8.5pt,baseline:13pt,where:center,below:12pt)
      }
      if has(slot("abstract-en")){
        full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:10pt,baseline:16pt)
      }
      if meta.keywords_en_list.len()>0{
        full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt,baseline:16pt,above:5pt)
      }
    }
  }
}
