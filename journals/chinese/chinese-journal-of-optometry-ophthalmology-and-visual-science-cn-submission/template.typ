#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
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
  set page(width:216mm,height:291mm,margin:(x:23mm,top:24.3mm,bottom:20.5mm),columns:2,numbering:"1",number-align:top+right)
  set columns(gutter:22.7pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let abst(en:false)={
    let keys=("objective","methods","results","conclusion")
    let labels=if en{("Objective:","Methods:","Results:","Conclusion:")}else{("目的：","方法：","结果：","结论：")}
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong(l) #c]}
    }).filter(v=>v!=none)
    if parts.len()>0{parts.join([ ])}else{s(if en{"abstract-en"}else{"abstract"})}
  }
  let front=block(width:100%,{
    row(meta.title,size:21pt,pitch:29pt,font:zh-serif,weight:"bold",where:left)
    v(6pt)
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:9pt,pitch:15pt,font:zh-serif,where:left)}
    if names.len()>0{row([作者单位：#units()],size:9.5pt,pitch:16pt,font:zh-kai)}
    if named{
      let em=authors.at(0,default:(:)).at("email",default:"")
      if has(em){row([第一作者Email：#em],size:9.5pt,pitch:15pt)}
      if has(g("correspondence")){row([通信作者：#g("correspondence")],size:9.5pt,pitch:15pt)}
    }
    if has(abst()){row([#text(font:zh-strong,weight:"bold")[摘　要：]#abst()],size:9pt,pitch:15pt,font:zh-serif)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:15pt,font:zh-serif)}
    if has(g("classification")) or has(g("document_code")) or has(g("doi")){
      row([#if has(g("classification")){[中图分类号：#g("classification")　]}
      #if has(g("document_code")){[文献标志码：#g("document_code")　]}
      #if has(g("doi")){[DOI: #g("doi")]}],size:9pt,pitch:15pt,font:zh-serif)
    }
    if named and has(g("funding")){row([基金项目：#g("funding")],size:9pt,pitch:15pt)}
    if has(g("title_en")){
      v(6pt)
      row(g("title_en"),size:12pt,pitch:17pt,font:latin-serif,weight:"bold",where:left)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:9pt,pitch:15pt,where:left)}
    if names.any(u=>has(en-unit(u))){row(units(en:true),font:latin-serif,size:9pt,pitch:15pt,where:left)}
    if named and has(g("correspondence_en")){row([Corresponding author: #g("correspondence_en")],font:latin-serif,size:9pt,pitch:15pt)}
    if has(abst(en:true)){row([#strong[Abstract:] #abst(en:true)],font:latin-serif,size:9pt,pitch:15pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:15pt)}
    if named and has(g("funding_en")){row([Fund program: #g("funding_en")],font:latin-serif,size:9pt,pitch:15pt)}
  })
  context{
    if query(footnote).len()>0 or measure(front,width:481.9pt).height>635pt{
      set page(columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  v(9pt)
  let first=s("body").at("children",default:(s("body"),)).find(x=>x.func()==heading and x.depth==1)
  let offset=if first!=none and first.body in ([引言],[前言],[绪论],[Introduction]){1}else{0}
  set heading(numbering:(..nums)=>{
    let c=nums.pos()
    if c.first()-offset>0 or c.len()>1{numbering("1.1.1",c.first()-offset,..c.slice(1))}
  },supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:10pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(left)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(g("ethics")){row([伦理审批：#g("ethics")],size:10.5pt,pitch:16.1pt)}
  s("body")
  place.flush()
  if has(g("conflict")){row([#strong[利益冲突声明]　#g("conflict")],size:9pt,pitch:14pt)}
  if named and has(g("contributions")){row([#strong[作者贡献声明]　#g("contributions")],size:9pt,pitch:14pt)}
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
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
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:8pt,leading:5pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:8pt,leading:5pt)
    }else{render-bib(slots.bibliography,size:8pt,leading:5pt)}
  }
}
