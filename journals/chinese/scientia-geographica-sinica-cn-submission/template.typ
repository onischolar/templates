#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutions=affiliations.map(u=>u.name).filter(present).dedup()
  let translation(unit)={
    let r=affiliations.find(u=>u.name==unit and present(u.at("name_en",default:none)))
    if r!=none {r.name_en}
  }
  let contributors(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>present(a.at(k,default:none)))
    if aa.len()>0 {
      align(center,block(sticky:true,above:12pt,below:7pt,text(font:if en {latin-serif}else{zh-fangsong},size:if en {10.5pt}else{14pt},aa.map(a=>{
        let nn=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in institutions and (not en or translation(u)!=none))
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(k)#if institutions.len()>1 and nn.len()>0 {super(nn.join(","))}]
      }).join(if en {", "}else{"，"}))))
      let lines=institutions.enumerate().map(((i,u))=>{
        let name=if en {translation(u)}else{u}
        if name!=none {[#if institutions.len()>1 {[#(i+1). ]}#name]}
      }).filter(x=>x!=none)
      if lines.len()>0 {
        align(center,block(below:7pt,text(size:if en {9pt}else{9pt},style:"normal",if en {[(#lines.join("; "))]}else{[（#lines.join("；")）]})))
      }
    }
  }
  let flow(sz:10.5pt,pitch:16.25pt,face:zh-serif,locale:"zh",indent:21pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let fields=(("收稿日期：","date_received"),("修订日期：","date_revised"),
    ("基金项目：","funding"),("Foundation: ","funding_en"),
    ("作者简介：","first_author_bio"),("通讯作者：","corresponding_author"),("联系方式：","contact"))
  let first-notes=fields.filter(((_,k))=>present(value(k)) and (named or k in ("date_received","date_revised")))
    .map(((title,k))=>[#strong(title)#value(k)])
  set footnote(numbering:n=>"("+str(calc.max(1,n - if first-notes.len()>0 {1}else{0}))+")")
  show footnote.entry:set text(size:7.5pt,font:zh-serif,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(k,v,follow:false)=if present(v) {block(sticky:follow,above:5pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:10pt,below:7pt,text(font:zh-serif,size:10.5pt,weight:"bold",it))
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set document(title:meta.title,author:authors.map(x=>x.name))
  let first-primary(node) = {
    if node.func() == heading and node.at("depth", default: 1) == 1 { node }
    else if node.has("children") {
      node.children.map(first-primary).find(x => x != none)
    }
    else if node.has("body") { first-primary(node.body) }
    else { none }
  }
  let first-raw-heading = first-primary(slots.at("body", default: []))
  set heading(numbering:(..ns)=>{
    let xs=ns.pos()
    let intro=first-raw-heading!=none and first-raw-heading.body==[引言]
    ((xs.first() - if intro {1}else{0},) + xs.slice(1)).map(str).join(".")
  })
  show heading:it=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if first==none or first.location()!=it.location() or it.body!=[引言] {
      block(sticky:true,above:if it.level==1 {10pt}else{7pt},below:if it.level==1 {8pt}else{5pt},
        text(font:zh-serif,size:if it.level==1 {14pt}else{10.5pt},weight:if it.level<=2 {"bold"}else{"regular"},it))
    }
  }
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  set figure.caption(separator:[#h(.5em)])
  show figure.caption:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show:flow()
  {
    show:flow(sz:9pt,pitch:16.25pt,indent:0pt)
    align(center,block(sticky:true,below:8pt,[
      #text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt,bottom-edge:0pt,meta.title)
      #if first-notes.len()>0 {set footnote(numbering:_=>[]);footnote(first-notes.join(linebreak()))}
    ]))
    if named {contributors()}
    let classes=(("中图分类号：","clc"),("文献标识码：","doc_code"),("文章编号：","article_number"))
      .filter(((_,k))=>present(value(k))).map(((s,k))=>[#strong(s)#value(k)])
    pad(x:18pt,[
      #field("摘要：",slots.at("abstract",default:none),follow:meta.keywords_list.len()>0)
      #if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"))}
      #if classes.len()>0 {block(above:5pt,classes.join(h(1.2em)))}
    ])
  }
  v(10pt)
  slots.body
  if named and "acknowledgements" in slots {section([致谢]);slots.acknowledgements}
  if slots.at("bibliography",default:none) not in (none,[]){
    section([参考文献])
    show:flow(sz:9pt,pitch:13.5pt,indent:0pt,just:false)
    set par(hanging-indent:18pt)
    slots.at("bib_manual", default: none)
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:4.5pt,{
        if e.target!=none {[#metadata(none)#label(e.target)]}
        if e.label!=none {[#e.label#h(.4em)]}
        e.body
      })
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(sz:10.5pt,pitch:16.25pt,face:latin-serif,locale:"en",indent:0pt,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:13pt,below:7pt,
      text(size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt,value("title_en"))))}
    if named {contributors(en:true)}
    field("Abstract: ",slots.at("abstract-en",default:none),follow:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {field("Key words: ",meta.keywords_en_list.join("; "))}
  }
  if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
