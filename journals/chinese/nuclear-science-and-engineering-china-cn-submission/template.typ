#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let all-units=aa.map(a=>a.affiliation_list).flatten()
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let actual=a.affiliation_list.map(u=>u.name).filter(n=>n!="").dedup()
    if actual.len()>0{actual}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let correspond=pv("corresponding_author")
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1 or a.name==correspond{super((if units.len()>1{ids}else{""}) + (if a.name==correspond{if ids!="" and units.len()>1{",*"}else{"*"}}else{""}))} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let eu=all-units.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let v=if en{if eu!=none{eu.name_en}else{en-units.at(i,default:"")}}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let base=(paper:"a4",margin:(x:25mm,y:25.4mm),header:none,numbering:"1",number-align:center+bottom)
  let front={
    if meta.title!=""{row(meta.title,size:18pt,step:25pt,font:zh-sans,w:"bold",centred:true,after:6pt)}
    if aa.len()>0{
      row(people(),size:12pt,step:17pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:9pt,step:15.5pt,centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:9pt,step:13.5pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("manuscript_no",[文章编号：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    field([DOI: ],pv("doi"),size:9pt,step:14.5pt,head:ens)
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:12pt,step:18pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:12pt,step:17pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:9pt,step:15.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
    v(7pt)
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:7.5pt,step:11pt,head:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:7.5pt,step:11pt,head:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let dual=g("body_columns")=="双栏"
  set columns(gutter:27pt)
  set page(..base,columns:if dual{2}else{1})
  context{
    if measure(front,width:160mm).height < 172mm{
      place(top,scope:"parent",float:true,clearance:4pt,front)
      if not blind{place(bottom,scope:"parent",float:true,clearance:4pt,details)}
    }else{
      set page(..base,columns:1)
      front
      if not blind{details}
      set page(..base,columns:if dual{2}else{1})
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  let caption-text(c)={
    if c.has("text"){c.text}else if c.has("children"){c.children.map(caption-text).join()}else if c.has("body"){caption-text(c.body)}else{""}
  }
  let c_en=g("captions_en").split("\n").map(line=>line.split("｜")).filter(v=>v.len()==2)
  show figure.caption:cap=>{
    cap
    let en=c_en.find(p=>p.first()==caption-text(cap.body))
    if en!=none{
      linebreak()
      text(font:ens,size:9pt)[#if cap.kind==table{[Table]}else{[Fig.]} #context cap.counter.display(cap.numbering) #en.last()]
    }
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:7.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  let pieces=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first=true
  for c in pieces{
    if first and c.func()==heading and c.depth==1{
      first=false
      if c.body in ([引言],[绪论],[Introduction]){
        preserve-heading(c,heading([0 引 言],numbering:none))
        counter(heading).update(0)
      }else{c}
    }else{c}
  }
  if has("appendix"){{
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
        show math.equation.where(block:true):set math.equation(numbering:n=>[(#ap-number(n))])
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold",centred:true))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
      let translated=bb.map(e=>{
          let pair=tr.find(k=>k.first()==e.key)
          if e.lang=="zh" and pair!=none{e.insert("body",[#e.body [#text(pair.last(),font:ens)]])}
          e
        })
      body=slots.at("bib_manual", default: none)+oni-bib-default(mode:"grid",entries:translated)
    }
    render-bib(body,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
