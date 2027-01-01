#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let english=meta.lang_code.starts-with("en")
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let face=if english{latin-serif}else{zh-serif}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({align(center,if english{[(Continued)]}else{[（續）]});v(4pt)})},repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:face,size:12pt,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if english{2em}else{2em},all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),gap:4pt,clearance:8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:none,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font) if font!=none
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(pos,c)
    })
  }
  let contact={
    if has(m("contact")){m("contact");parbreak()}
    else{
      let first=authors.find(a=>has(a.at("email",default:"")))
      if first!=none{[#first.name, E-mail: #first.email];parbreak()}
    }
    if has(m("funding")){m("funding");parbreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let title-page(title,keys,en:false,first:false)={
    let font=if en{latin-serif}else{none}
    if has(title){row(title,font:font,size:18pt,weight:"bold",pos:center,above:36pt,below:30pt,sticky:true)}
    for (i,a) in authors.enumerate(){
      let name=if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
      let person={
        name
        if first and i==0 and has(contact){footnote(numbering:"*",contact)}
      }
      row(person,font:font,size:13pt,pos:center,above:12pt,below:3pt,sticky:true)
      let units=a.at("affiliation_list",default:()).map(u=>if en and has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
      for unit in units{row(unit,font:font,size:12pt,pos:center,above:0pt,below:3pt)}
    }
    if has(keys){row([#strong[#if en{[Keywords: ]}else{[關鍵詞：]}]#keys],font:font,above:30pt,below:3pt)}
    if has(m("jel")){row([#strong[#if en{[JEL classification: ]}else{[JEL 分類代號：]}]#m("jel")],font:font,above:0pt,below:6pt)}
  }
  let abstract-page(body,en:false)=if has(body){
    let font=if en{latin-serif}else{none}
    row(if en{[ABSTRACT]}else{[摘　要]},font:font,size:14pt,weight:"bold",pos:center,above:40pt,below:12pt,sticky:true)
    row(body,font:font)
  }
  let mainkeys=meta.keywords_list.join(if english{", "}else{"、"})
  title-page(meta.title,mainkeys,en:english,first:true)
  if has(s("abstract")){
    pagebreak(weak:true)
    abstract-page(s("abstract"),en:english)
  }
  pagebreak(weak:true)
  set page(numbering:"1",number-align:bottom+center)
  counter(page).update(1)
  counter(footnote).update(0)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    n.map(str).join(".")+if n.len()==1{"."}else{""}
  })
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<aep-art>])
    block(width:100%,align(center,[#if english{[Insert ]}#f.supplement#if n!=none{[ #n]}#if english{[ here.]}else{[ 置於此處。]}]))
  }
  let table-content(body)=context {
    let start=here()
    counter("aep-table-note").update(0)
    {
      show footnote:f=>{
        counter("aep-table-note").step()
        context{let mark=numbering("a",counter("aep-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<aep-table-note>]}
      }
      body
    }
    context{
      for m in query(selector(<aep-table-note>).after(start).before(here())){block(width:100%,above:4pt,align(left,[#super(m.value.mark) #m.value.body]))}
    }
  }
  show footnote.entry:e=>context{if not query(<aep-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  {
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:if english{[Table]}else{[表]},body:t,title:none,note:none,translated:none,footnotes:()))<aep-art>])
      block(width:100%,align(center,if english{[Insert table here.]}else{[表置於此處。]}))
    }
  if has(s("body")){s("body")}
  if has(s("notes")){s("notes")}
  if has(s("appendix")){
    {
      let app-heads(c)={
        if c.func()==heading and c.at("depth",default:c.at("level",default:1))==1{1}
        else if c.has("children"){c.children.fold(0,(total,child)=>total+app-heads(child))}
        else if c.has("body"){app-heads(c.body)}
        else if c.has("child"){app-heads(c.child)}
        else{0}
      }
      let count=app-heads(s("appendix"))
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{let name=if english{"Appendix"}else{"附錄"};if count>1{name+" "+str(n.first())}else{name}}
        else{n.map(str).join(".")}
      })
      show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[附圖]},numbering:if english{n=>"A"+str(n)}else{"1"})
      show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[附表]},numbering:if english{n=>"A"+str(n)}else{"1"})
      s("appendix")
    }
  }
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
  }
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none)[#if english{[References]}else{[參考文獻]}]
    if has(manual){manual}
    if all.len()>0{
      let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  let tail-title=if english{m("chinese_title")}else{m("title_en")}
  let tail-keys=if english{m("chinese_keywords")}else{meta.keywords_en_list.join(", ")}
  let tail-abstract=if english{m("chinese_abstract")}else{s("abstract-en")}
  if has(tail-title) or has(tail-keys) or has(tail-abstract){
    pagebreak(weak:true)
    set page(numbering:none)
    if has(tail-title) or has(tail-keys){
      if english{oni-passage("zh-TW",title-page(tail-title,tail-keys))}
      else{title-page(tail-title,tail-keys,en:true)}
    }
    if has(tail-abstract){
      if has(tail-title) or has(tail-keys){pagebreak(weak:true)}
      if english{oni-passage("zh-TW",abstract-page(tail-abstract))}
      else{abstract-page(tail-abstract,en:true)}
    }
  }
  context {
    let items=query(<aep-art>).map(x=>x.value)
    if items.len()>0{
      pagebreak(weak:true)
      set page(numbering:none)
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        let caption=if x.n!=none or x.title!=none{[#x.supplement#if x.n!=none{[ #x.n]}#if x.title!=none{[ #x.title]}]}else{none}
        if x.kind==table{
          if caption!=none{row(caption,size:11pt,pos:center,above:3pt,below:5pt,sticky:true)}
          table-content(x.body)
        }else{
          align(center,x.body)
          if caption!=none{row(caption,size:11pt,pos:center,above:5pt,below:3pt)}
        }
        if x.translated!=none{row(x.translated,size:11pt,pos:center)}
        if x.note!=none{row(x.note,size:11pt,pos:left)}
        x.footnotes
      }
    }
  }

}
