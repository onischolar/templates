#import "/__oni__/prelude.typ": *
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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif
  let size=10.8pt
  let pitch=16.5pt
  let lead=pitch - size
  let width=408.2pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.24*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:10.5pt)[#counter(page).display()])
  let head=context if counter(page).get().first()>1{
    let title=if g("short_title")!=""{g("short_title")}else{meta.title}
    if measure(text(size:10pt,title)).width<=width{
      align(center,text(size:9.7pt,font:face,title))
      v(3pt)
      line(length:100%,stroke:.75pt)
    }
  }
  set page(width:185mm,height:260mm,margin:(inside:59.5pt,outside:56.7pt,top:76pt,bottom:68pt),header:head,header-ascent:20pt,numbering:none,footer:folio,footer-descent:12pt,binding:left)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let hnum(..n)={
    let a=n.pos()
    let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{hnum(..counter(heading).at(h.location()))}}
    block(width:100%,above:if h.level==1{pitch}else{lead},below:if h.level==1{pitch}else{lead},sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:zh-serif,weight:"bold",size:if h.level==1{14pt}else{size},[#n#h.body])))
    })
  }
  let circ(n,rad:.28em,entry:false)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{box(circle(radius:if n < 100{rad}else{1.2*rad},stroke:.025em,inset:0pt,align(center+horizon,if entry{text(size:.56em,top-edge:"cap-height",bottom-edge:"baseline",str(n))}else{text(size:.56em,str(n))})))}
  set footnote(numbering:circ)
  set footnote.entry(gap:4pt,indent:0pt,clearance:8pt,separator:line(length:102pt,stroke:.25pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    set text(font:face,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
    let mark=circ(n,rad:.44em,entry:true)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:4.2pt,spacing:4.2pt,justify:true)
    block(breakable:true,[#link(loc,mark)#h(.6em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  let double-rule=block(width:100%,above:0pt,below:0pt,stack(dir:ttb,spacing:1.4pt,line(length:100%,stroke:.4pt),line(length:100%,stroke:.4pt)))
  let body-items=s("body").fields().at("children",default:(s("body"),))
  let toc-heads=body-items.filter(el=>el.func()==heading and el.fields().at("depth",default:1)==1)
  let front(measuring:false)={
    v(34pt)
    row(meta.title,fs:22pt,font:zh-serif,weight:"bold",where:center,gap:0pt)
    if g("subtitle")!=""{v(10pt);row([——#g("subtitle")],fs:16pt,font:face,where:center,gap:0pt)}
    if has("abstract") or meta.keywords_list.len()>0{
      v(48pt)
      pad(x:22.7pt,{
        set text(font:zh-kai,size:10.8pt,top-edge:10.8pt,bottom-edge:0pt)
        set par(leading:7.2pt,spacing:7.2pt,first-line-indent:(amount:2em,all:true),justify:true)
        if has("abstract"){[#text(font:zh-sans,weight:"bold")[内容提要]#h(1em)#if measuring{flatten(s("abstract"))}else{notes(s("abstract"))}]}
        if meta.keywords_list.len()>0{parbreak();[#text(font:zh-sans,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")]}
      })
      if toc-heads.len()>0{
        v(24pt)
        align(center,block(width:305pt,stroke:.35pt,inset:12pt,breakable:true,{
          set text(font:zh-kai,size:10.8pt,top-edge:10.8pt,bottom-edge:0pt)
          set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt)
          align(center,text(font:zh-sans,weight:"bold")[目　次])
          for (i,h) in toc-heads.enumerate(){block(width:100%,above:7.2pt,below:0pt,align(left,[#numbering("一",i+1)、#h.body]))}
        }))
      }
      v(pitch)
    }else{v(pitch)}
  }
  front()
  if has("abstract") and toc-heads.len()>0{pagebreak(weak:true)}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=width
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("cls-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      if head.func()==table.header{args.insert("stroke",none)}
      let raw-align=args.at("align",default:(auto,)*t.columns.len())
      args.insert("align",(i,j)=>{
        if head.func()==table.header and j==1{center+top}
        else{
          let a=if raw-align in (auto,left,right,center,left+top,right+top,center+top){raw-align}else{raw-align.at(i,default:auto)}
          if a==auto{left+top}else if a in (left,right,center){a+top}else{a}
        }
      })
      if same{args.insert("columns",(1fr,)*t.columns.len())}
      let title=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,fill:none,context{
        let pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let next=pos.page>first.page
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:9pt)[续表 #no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,table.hline(stroke:.5pt),..head.children,table.hline(stroke:.25pt)),..cells.slice(1),table.hline(stroke:.5pt))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        newt
        bits.slice(1).join()
      })
      content
    }
  }
  notes(s("body"))
  if has("appendix"){
    render-appendix(notes(s("appendix")))
  }
  if other-style and slots.at("bibliography", default: none) not in (none, [], [ ]) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    double-rule
    if g("title_en")!=""{row(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",where:center,gap:lead)}
    if has("abstract-en"){row([#strong[Abstract: ]#notes(s("abstract-en"))],font:latin-serif,gap:lead,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:lead,indent:2em)}
    double-rule
  }
  if not blind and (authors.len()>0 or g("author_bio")!="" or g("funding")!="" or g("contact")!="" or g("exclusive")!="" or has("acknowledgements")){
    pagebreak(weak:true)
    set page(header:none,footer:none)
    v(18pt)
    row([作者资料（单独提交）],fs:18pt,font:zh-sans,where:center,gap:pitch)
    row([题名：#meta.title],weight:"bold",gap:pitch)
    for a in authors{
      row([姓名：#a.name],weight:"bold")
      if a.affiliation_list.len()>0{row([工作单位：#a.affiliation_list.map(u=>u.name).dedup().join("、")])}
      if a.at("email",default:"") not in ("",none){row([电子邮箱：#a.email])}
    }
    for (k,l) in (author_bio:"作者简介",contact:"联系方式",funding:"课题及基金",exclusive:"专投情况"){
      if g(k)!=""{row([#l：#g(k)])}
    }
    if has("acknowledgements"){row([致谢：#notes(s("acknowledgements"))])}
  }
}
