#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten()
    .map(u=>u.name).filter(has).dedup()
  let aname(a)={
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,fs:12pt,pitch:18pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  row(meta.title,fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",where:center)
  if authors.len()>0{
    v(8pt)
    row(authors.map(aname).join("　"),where:center)
  }
  v(8pt)
  if has(s("abstract")){row([#text(font:zh-strong)[〔摘要〕]#s("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[〔关键词〕]#meta.keywords_list.join("　")],fs:11pt)}
  if has(g("classification")){row([〔中图分类号〕#g("classification")],fs:10.5pt)}
  if named and (has(g("funding")) or has(g("author_bio")) or units.len()>0){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:10.5pt,pitch:15pt)}
      if units.len()>0{row([作者单位：#units.join("；")],fs:10.5pt,pitch:15pt)}
      if has(g("funding")){row([基金项目：#g("funding")],fs:10.5pt,pitch:15pt)}
    }))
  }
  v(12pt)
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  // Move source notes before layout to avoid native page-foot duplication.
  // Citations remain numeric and keep their original links.
  let end-counter=counter("moc-endnotes")
  let anchor(n)=label("moc-note-"+str(n))
  let mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      [#metadata((n:n,body:f.body))<moc-note>#super(link(anchor(n),[〖#n〗]))]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let endnotes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,endnotes(c.body))}
    else if c.func()==par{par(endnotes(c.body))}
    else if c.func()==strong{strong(endnotes(c.body))}
    else if c.func()==emph{emph(endnotes(c.body))}
    else if c.func()==link{link(c.dest,endnotes(c.body))}
    else if c.func()==list.item{list.item(endnotes(c.body))}
    else if c.func()==enum.item{
      if c.fields().at("number",default:none)==none{enum.item(endnotes(c.body))}
      else{enum.item(c.number,endnotes(c.body))}
    }
    else if c.func()==list{list(..c.children.map(endnotes),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(endnotes),tight:c.tight)}
    else{c}
  }
  show table.cell:c=>if has-note(c.body){endnotes(c.body)}else{c}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  endnotes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];endnotes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:12pt,font:zh-strong,weight:"bold"))
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt)
  }
  context{
    let notes=query(<moc-note>)
    if notes.len()>0{
      block(sticky:true,row([注释],fs:12pt,font:zh-strong,weight:"bold"))
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5.5pt,spacing:5.5pt)
      for n in notes{
        [#link(n.location(),[〖#n.value.n〗])#h(.4em)#n.value.body#anchor(n.value.n)]
        parbreak()
      }
    }
  }
  if named and has(g("contact")){row([联系方式：#g("contact")],fs:10.5pt)}
  if has(g("title_en")) or (has(s("abstract-en"))){
    v(14pt)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
    }
    let english-names=authors.filter(a=>has(a.at("name_en",default:none)))
    if english-names.len()>0{
      row(english-names.map(a=>a.name_en).join(", "),font:latin-serif,where:center)
    }
    if has(s("abstract-en")){
      row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:11pt)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:11pt)
    }
  }

}
