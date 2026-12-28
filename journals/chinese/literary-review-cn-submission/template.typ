#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%87%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%96%87%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=12pt
  let pitch=18.65pt
  let lead=pitch - size
  let width=481.9pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.24*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  let units=authors.map(a=>{
    let us=a.affiliation_list.map(u=>u.name).dedup()
    if us.len()>0{if authors.len()>1{[#a.name：#us.join("、")]}else{us.join("、")}}
  }).filter(x=>x not in (none,[], "")).join("；")
  let star-note=if not blind and g("funding")!=""{g("funding")}else{[]}
  let hasstar=star-note not in (none,[], "")
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:10.5pt)[#counter(page).display()])
  let head=context if counter(page).get().first()>1{
    let title=if g("short_title")!=""{g("short_title")}else{meta.title}
    if measure(text(size:10pt,title)).width<=width{
      align(center,text(size:10pt,font:zh-kai,title))
    }
  }
  set page(width:210mm,height:285mm,margin:(inside:65.2pt,outside:48.2pt,top:85pt,bottom:58pt),header:head,header-ascent:14pt,numbering:none,footer:folio,footer-descent:12pt,binding:left)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let hnum(..n)={
    let a=n.pos()
    let i=a.last()
    if a.len()==1{[#numbering("一",i)#h(1em)]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:if h.level==1{30pt}else{lead},below:if h.level==1{28pt}else{lead},sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:zh-serif,weight:"bold",size:if h.level==1{17pt}else{size},[#n#h.body])))
    })
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(gap:7pt,indent:0pt,clearance:12pt,separator:line(length:96pt,stroke:.4pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=numbering(e.note.numbering,..counter(footnote).at(e.note.location()))
    set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:7pt,spacing:7pt,justify:true)
    block(breakable:true,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.6em)#e.note.body])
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
  let front(mark:[],measuring:false)={
    v(74pt)
    row([#meta.title#if g("subtitle")==""{mark}],fs:25pt,font:zh-sans,where:center,gap:0pt)
    if g("subtitle")!=""{v(25pt);row([——#g("subtitle")#mark],fs:17pt,font:face,where:center,gap:0pt)}
    if authors.len()>0{v(36pt);row(authors.map(a=>a.name).join("　"),fs:14pt,font:zh-kai,where:center,gap:0pt)}
    if has("abstract") or meta.keywords_list.len()>0{
      v(54pt)
      pad(x:24.9pt,{
        set text(font:zh-fangsong,size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
        if has("abstract"){[#text(font:zh-serif,weight:"bold")[内容提要]#h(1em)#if measuring{flatten(s("abstract"))}else{notes(s("abstract"))}]}
        if meta.keywords_list.len()>0{parbreak();[#text(font:zh-serif,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("；")]}
      })
      v(38pt)
    }else{v(pitch)}
  }
  let mark=if hasstar{footnote(numbering:_=>"*",star-note)}else{[]}
  front(mark:mark)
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
    set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.5pt}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if t.func()!=table or f.caption==none{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("lr-table-start-"+str(no))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here().page()>first.page
        let title=block(width:tw,sticky:true,above:0pt,below:4pt,align(left,text([续表 #no],font:face,size:9pt)))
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

  context{
    // Native footnotes must not be left before their in-text marker when a
    // dense first paragraph follows a tall title/abstract block. Reserve
    // its measurable space, but let a genuinely long note span pages.
    let items=s("body").fields().at("children",default:(s("body"),))
    let k=items.position(el=>el.func()==footnote)
    let start=if k==none{0}else{items.slice(0,k).enumerate().filter(((i,el))=>el.func()==parbreak).map(((i,el))=>i+1).at(-1,default:0)}
    let after=if k==none{none}else{items.slice(k).position(el=>el.func()==parbreak)}
    let stop=if after==none{items.len()}else{k+after}
    let first=if k==none{()}else{items.slice(start,stop)}
    let titles=items.slice(0,start).filter(el=>el.func()==heading).map(el=>if el.fields().at("depth",default:1)==1{75pt}else{size+2*lead}).sum(default:0pt)
    let note-items=first.filter(el=>el.func()==footnote)
    if k != none and k < 80 and note-items.len() > 0{
      let nh=measure(block(width:width,{
        set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
        for el in note-items{block(above:7pt,flatten(el.body))}
      }),width:width).height
      let longest=calc.max(..note-items.map(el=>measure(block(width:width,{
        set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
        flatten(el.body)
      }),width:width).height))
      let sh=if hasstar{measure(block(width:width,text(size:9pt,star-note)),width:width).height}else{0pt}
      let bh=measure(block(width:width,first.filter(el=>el.func()!=footnote and repr(el.func())!="context").join()),width:width).height
      let needed=titles+bh+nh+sh+18pt
      let fheight=measure(block(width:width,front(measuring:true)),width:width).height
      let remain=285mm - 85pt - 58pt - fheight
      if longest < 0.25*(285mm - 85pt - 58pt) and nh < 0.55*(285mm - 85pt - 58pt) and needed > remain{pagebreak(weak:true)}
    }
  }
  notes(s("body"))
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has("appendix"){
    render-appendix(s("appendix"),flow:notes)
  }
  if not blind{
    if units not in (none,[], ""){row([［作者单位：#units］],font:zh-fangsong,where:right,gap:pitch)}
    if g("author_bio")!=""{row(g("author_bio"),font:zh-fangsong,where:right,gap:lead)}
    if has("acknowledgements"){notes(s("acknowledgements"))}
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:pitch)}
    if has("abstract-en"){row([#strong[Abstract: ]#notes(s("abstract-en"))],font:latin-serif,gap:lead)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:lead)}
  }
}
