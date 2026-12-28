#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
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

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=11pt
  let pitch=16pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:center+bottom,columns:2)
  set columns(gutter:17pt)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else if p.len()==4{[（#i）]}
    else{[#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{1em},
        text(font:zh-serif,size:if h.level==1{12pt}else{body-size},[#n#h.body])))
    })
  }
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let field(label,value)=if value not in (none,[], ""){
    full([#strong(label)#value])
  }
  let fund=not meta.is_blind and g("funding")!=""
  let front={
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:11pt,gap:4pt)}
    full(meta.title,font:zh-serif,size:20pt,weight:"bold",gap:8pt)
    if g("subtitle")!=""{full([——#g("subtitle")],size:13pt,weight:"bold")}
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
      let ens=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(n=>n not in (none,"")).dedup()
      full([#if units.len()>0{[#units.join("；")　]}#a.name],size:10.5pt,gap:2pt)
      if a.at("name_en",default:"") not in (none,"") or ens.len()>0{
        full([#a.at("name_en",default:"")#if ens.len()>0{[，#ens.join("; ")]}],font:latin-serif,size:10pt,gap:2pt)
      }
    }
    if has("abstract"){field([摘要：],s("abstract"))}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
    if fund{field([基金项目：],g("funding"))}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  place(top,scope:"parent",float:true,clearance:8pt,front)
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
  let end-counter=counter("art-endnotes")
  let anchor(n)=label("art-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),"["+str(n)+"]"))
      [#metadata((n:n,body:flatten-note(f.body))) <art-endnote>]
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
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引言],[结语],[尾声])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);render-endnotes(item)}}else{render-endnotes(item)}
      }else{render-endnotes(item)}
    }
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
  if not meta.is_blind{
    if g("author_bio")!=""{field([作者简介：],g("author_bio"))}
    if g("contact")!=""{field([联系方式：],g("contact"))}
    for a in authors{
      if a.at("email",default:"") not in (none,""){field([#a.name：],a.email)}
    }
    if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  }
  context{
    let notes=query(<art-endnote>)
    if not other-style {for e in slots.bib_entries{if e.at("target",default:none)!=none{[#metadata(none)#label(e.target)]}}}
    if notes.len()>0{
      block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt)[注释])
      set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),"["+str(n)+"]") #h(.35em)#e.value.body]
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
}
