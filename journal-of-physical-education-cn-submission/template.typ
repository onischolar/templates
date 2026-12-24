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
  let names=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let author(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in names).dedup()
      .map(u=>str(names.position(x=>x==u)+1))
    [#name#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #[#(i+1). ]#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:297mm,margin:(x:25mm,top:25mm,bottom:25mm),columns:1,numbering:"1",number-align:top+right)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,inset:(x:7mm),{
    row(meta.title,size:20pt,pitch:29pt,font:zh-strong,weight:"bold",where:center)
    v(6pt)
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:12pt,pitch:18pt,font:zh-serif,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:9pt,pitch:15.7pt,font:zh-kai)}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],size:10.5pt,pitch:17pt,font:zh-kai)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt,pitch:17pt,font:zh-kai)}
    if has(g("classification")) or has(g("document_code")) or has(g("article_no")){
      row([#if has(g("classification")){[中图分类号：#g("classification")　]}
      #if has(g("document_code")){[文献标志码：#g("document_code")　]}#if has(g("article_no")){[文章编号：#g("article_no")]}],size:10.5pt,pitch:16pt)
    }
    if has(g("title_en")){row(g("title_en"),size:14pt,pitch:20pt,font:latin-serif,where:center,weight:"bold")}
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:12pt,pitch:18pt,where:center)}
    if names.any(u=>has(en-unit(u))){row([(#units(en:true))],font:latin-serif,size:9pt,pitch:15pt,where:center)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10pt,pitch:16pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("；")],font:latin-serif,size:10pt,pitch:16pt)}
  })
  let notes=if named and ("received","funding","author_bio","correspondence").any(k=>has(g(k))){
    block(width:100%,{
      line(length:30%,stroke:.5pt)
      for (k,label) in (("received","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者")){
        if has(g(k)){row([#label：#g(k)],size:9pt,pitch:14pt)}
      }
    })
  }else{[]}
  if has(notes){place(bottom,float:true,clearance:12pt,notes)}
  front
  v(9pt)
  let first=s("body").at("children",default:(s("body"),)).find(x=>x.func()==heading and x.depth==1)
  let offset=if first!=none and first.body in ([引言],[前言],[绪论]){1}else{0}
  set heading(numbering:(..nums)=>{
    let a=nums.pos();let n=a.first()-offset
    if n>0{[#numbering("1.1.1.1",n,..a.slice(1))#h(1em)]}
  },supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:12pt)
  show heading:set block(sticky:true,above:8.7pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  let end-counter=counter("tyxk-endnotes")
  let anchor(n)=label("tyxk-note-"+str(n))
  let circ(n)=if n<=20{str.from-unicode(0x245f+n)}else{str(n)}
  let mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      [#metadata((n:n,body:f.body))<tyxk-note>#super(link(anchor(n),[#circ(n)]))]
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
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  endnotes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];endnotes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],size:12pt,font:zh-strong,weight:"bold"))
    let mapping(k)={
      let result=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{result.insert(parts.first(),parts.slice(1).join("="))}
      }
      result
    }
    let ov=mapping("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:5.5pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:5.5pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:5.5pt)}
  }
  context{
    let notes=query(<tyxk-note>)
    if notes.len()>0{
      block(sticky:true,row([注释],size:12pt,font:zh-strong,weight:"bold"))
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5.5pt,spacing:5.5pt)
      for n in notes{
        [#link(n.location(),[#circ(n.value.n)])#h(.4em)#n.value.body#anchor(n.value.n)]
        parbreak()
      }
    }
  }

}
