#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/GB-T-7714%E2%80%942025%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89/GB-T-7714%E2%80%942025%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89.csl")
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=12pt
  let pitch=20pt
  let lead=pitch - size
  let width=210mm - 144pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      align(where,c)
    })
  }
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:pitch,below:lead,sticky:true,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(left,text(font:zh-sans,weight:"medium",size:if h.level==1{14pt}else{12pt},h.body))
  })
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt,indent:0pt,clearance:12pt,separator:line(length:100pt,stroke:.4pt))
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1.6em,leading:5pt,spacing:5pt,justify:true)
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
    let mark=str(n)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:5pt,spacing:5pt,justify:true)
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
  row(meta.title,fs:22pt,font:zh-serif,weight:"regular",gap:7pt)
  if g("subtitle") not in (none,""){row([——#g("subtitle")],fs:16pt,gap:6pt)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("｜"),fs:12pt,gap:12pt)
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name).dedup().join("、"))
    let mapped=authors.zip(units).filter(x=>x.last() not in ("",none))
    if mapped.len()>0{
      let all=mapped.map(x=>x.last()).dedup()
      row(if all.len()==1{[#all.first()]}else{mapped.map(x=>[#x.first().name（#x.last()）]).join([；])},fs:10pt,gap:5pt)
    }
  }
  if not blind and g("author_bio") not in (none,""){row([作者简介：#g("author_bio")],fs:10pt,gap:5pt)}
  if has("abstract") or meta.keywords_list.len()>0{
    line(length:100%,stroke:.4pt)
    if has("abstract"){row([#text(font:zh-sans)[［摘　要］]#notes(s("abstract"))],fs:11pt,gap:8pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans)[［关键词］]#meta.keywords_list.join("　")],fs:11pt,gap:8pt)}
    line(length:100%,stroke:.4pt)
  }
  v(12pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:10pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.25pt}))
    show table:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=width
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("fa-table-start-"+str(no))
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
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:10pt)[续表 #no])))}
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
  if has("appendix"){heading(numbering:none)[附录];notes(s("appendix"))}
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en") not in (none,"") or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    if g("title_en") not in (none,""){row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold")}
    if has("abstract-en"){row([#strong[Abstract: ]#notes(s("abstract-en"))],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if not blind{
    if g("funding") not in (none,""){row([基金项目：#g("funding")],fs:10pt)}
    if has("acknowledgements"){row([致谢：#notes(s("acknowledgements"))],fs:10pt)}
    if g("contact") not in (none,""){row([联系方式：#g("contact")],fs:10pt)}
  }
}
