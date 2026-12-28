#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=20pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[#i. ]}
    else if p.len()==3{[（#i）]}
    else{[#i）]}
  }
  set heading(numbering:section)
  show heading: h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(left,pad(left:if h.level==1{0pt}else{2em},text(
        font:zh-serif,size:if h.level==1{14pt}else{size},[#n#h.body])))
    })
  }
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,stick:false)=block(
    width:100%,above:gap,below:gap,sticky:stick,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  let field(lbl,val,font:zh-serif,fs:size)=if val not in (none,"",[]){
    full([#text(font:zh-fangsong,weight:"bold")[#lbl]#val],font:font,fs:fs)
  }
  full(meta.title,fs:20pt,gap:16pt,stick:true)
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!=""{
    block(width:100%,above:lead,below:pitch,{
      line(length:100%,stroke:.4pt)
      set text(font:zh-kai,size:11pt,top-edge:11pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
      if has("abstract"){[#text(font:zh-fangsong)[摘要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-fangsong)[关键词：]#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!=""{[#text(font:zh-fangsong)[中图分类号：]#g("classification")]}
      if g("classification")!="" and g("document_code")!=""{h(1em)}
      if g("document_code")!=""{[#text(font:zh-fangsong)[文献标识码：]#g("document_code")]}
      line(length:100%,stroke:.4pt)
    })
  }
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  let flatten-note(c)={
    if c.func()==footnote{flatten-note(c.body)}
    else if c.func()==[].func(){c.children.map(flatten-note).join()}
    else if c.func()==strong{strong(flatten-note(c.body))}
    else if c.func()==emph{emph(flatten-note(c.body))}
    else if c.func()==link{if c.dest in native{flatten-note(c.body)}else{link(c.dest,flatten-note(c.body))}}
    else{c}
  }
  let end-counter=counter("adr-endnotes")
  let anchor(n)=label("adr-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),numbering("①",n)))
      [#metadata((n:n,body:flatten-note(f.body))) <adr-endnote>]
    }
  }
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{note-mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==par{par(render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{if c.dest in native{render-endnotes(c.body)}else{link(c.dest,render-endnotes(c.body))}}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  render-endnotes(s("body"))
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){render-appendix(s("appendix"),bare:{heading(numbering:none)[附录]},transform:x=>render-endnotes(x))}
  context{
    let notes=query(<adr-endnote>)
    if not other-style {for e in slots.bib_entries{if e.at("target",default:none)!=none{[#metadata(none)#label(e.target)]}}}
    if notes.len()>0{
      block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-fangsong,size:10.5pt,weight:"bold")[注释：])
      set text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.7em,leading:7pt,spacing:7pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),numbering("①",n)) #h(.25em)#e.value.body]
        parbreak()
      }
    }
  }
  if not other-style and slots.at("bib_manual",default:none) not in (none,[],[ ],"") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if other-style and (slots.bib_entries.len() > 0 or slots.at("bibliography",default:none) not in (none,[],[ ],"") or slots.at("bib_manual",default:none) not in (none,[],[ ],"")) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:14pt,weight:"bold",gap:pitch,stick:true)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if g("ai_statement")!=""{
    field([AI使用致谢：],g("ai_statement"))
  }
  if not meta.is_blind{
    if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
    field([基金项目：],g("funding"))
    if authors.len()>0 or g("author_bio")!="" or g("contact")!="" or g("contact_email")!=""{
      full([作者信息],font:zh-fangsong,fs:11pt,weight:"bold",gap:8pt,stick:true)
      let private-field(lbl,val)=if val not in (none,"",[]){
        full([#strong(lbl)#val],font:zh-fangsong,fs:10.5pt,gap:3pt)
      }
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(u=>u not in ("",none)).dedup()
        full([#a.name#if a.at("corresponding",default:false){[（通讯作者）]}#if units.len()>0{[　#units.join("；")]}],
          font:zh-fangsong,fs:10.5pt,gap:3pt)
      }
      private-field([作者简介：],g("author_bio"))
      private-field([联系方式：],g("contact"))
      let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e not in ("",none))
      if g("contact_email")!=""{emails.push(g("contact_email"))}
      private-field([电子邮箱：],emails.dedup().join("；"))
    }
  }
}
