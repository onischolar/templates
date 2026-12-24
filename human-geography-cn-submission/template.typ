#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,fs:10.5pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  v(6pt)
  row(meta.title,fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",where:center)
  if has(g("subtitle")){row([——#g("subtitle")],fs:14pt,pitch:20pt,where:center)}
  if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),font:zh-kai,fs:12pt,pitch:18pt,where:center)}
  if units.len()>0{row([（#unitline()）],fs:9pt,where:center)}
  v(6pt)
  if named and (has(g("funding")) or has(g("author_bio")) or has(g("correspondence")) or has(g("contact"))){
    place(bottom,float:true,block(width:100%,{
      if has(g("funding")){row([#strong[基金项目：]#g("funding")],fs:9pt,pitch:14pt)}
      if has(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:9pt,pitch:14pt)}
      if has(g("correspondence")){row([#strong[通讯作者：]#g("correspondence")],fs:9pt,pitch:14pt)}
      if has(g("contact")){row([#strong[联系方式：]#g("contact")],fs:9pt,pitch:14pt)}
    }))
  }
  if has(g("title_en")){
    v(10pt)
    row(upper(g("title_en")),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
    if has(g("subtitle_en")){row(upper(g("subtitle_en")),font:latin-serif,fs:13pt,pitch:19pt,weight:"bold",where:center)}
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:11.25pt,where:center)}
  if units.any(u=>has(unit-en(u))){
    row([(#unitline(en:true))],font:latin-serif,fs:9pt,where:center)
  }
  if has(s("abstract-en")){
    v(6pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:12pt,pitch:18pt)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(6pt)
  if has(s("abstract")){
    row([#text(font:zh-strong)[提 要：]#s("abstract")],font:zh-serif,fs:10.5pt)
  }
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,fs:10.5pt)}
  if has(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:9pt)}
  v(9pt)
  let hnum(..nums)={
    let a=nums.pos()
    let n=a.last()
    if a.len()<=3{[#numbering("1.1.1",..a)#h(1em)]}
    else if a.len()==4{[（#n）]}
    else{[#n)#h(.5em)]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  // Move source notes before layout to avoid native page-foot duplication.
  // Citations remain numeric and keep their original links.
  let end-counter=counter("hg-endnotes")
  let anchor(n)=label("hg-note-"+str(n))
  let circ(n)=if n<=20{str.from-unicode(0x245f+n)}else{str(n)}
  let mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      [#metadata((n:n,body:f.body))<hg-note>#super(link(anchor(n),[#circ(n)]))]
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
  set figure(gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif)[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
      c
      if bilingual{
        show block.where(above:.35em):it=>if it.body.func()!=align{
          context align(center,text(font:latin-serif)[Table #numbering(c.numbering,..c.counter.get()) #it.body])
        }
        parts.last()
      }
    }))
    f
  }
  set table(stroke:(_,y)=>(top:if y==0{1pt},bottom:if y==0{.5pt}),
    inset:(x:3pt,y:2.75pt))
  show table:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  endnotes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];endnotes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  context{
    let notes=query(<hg-note>)
    if notes.len()>0{
      block(sticky:true,row([注释],fs:12pt,font:zh-strong,weight:"bold"))
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5.5pt,spacing:5.5pt)
      for n in notes{
        [#link(n.location(),[#circ(n.value.n)])#h(.4em)#n.value.body#anchor(n.value.n)]
        parbreak()
      }
    }
  }
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:12pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:4pt)
      let entries=slots.bib_entries.enumerate().map(((i,e))=>{
        if has(ov.at(e.key,default:none)){
          if e.label==none{e.insert("label",[\[#(i+1)\]])}
          e.insert("body",ov.at(e.key))
        }
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:4pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt)}

  }
}
