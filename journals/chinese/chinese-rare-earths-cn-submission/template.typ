#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=zh-fangsong
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let listed=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
    if listed.len()>0{listed}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let unit-info=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let old-en=pv("units_en").split("\n")
  let en-units=units.enumerate().map(((i,u))=>{let item=unit-info.find(x=>x.at("name",default:"")==u);let name=if item==none{""}else{item.at("name_en",default:"")};if name!=""{name}else{old-en.at(i,default:"")}})
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let raw=if en{en-auth.at(i,default:"")}else{a.name}
    let n=if not en and raw.clusters().len()==2 and raw.clusters().all(c=>c.match(regex("[一-龥]"))!=none){raw.clusters().join("　")}else{raw}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1 or pv("corresponding_authors").split(",").map(str.trim).contains(str(i+1)){
      super((if units.len()>1{ids}else{""})+if pv("corresponding_authors").split(",").map(str.trim).contains(str(i+1)){"*"}else{""})
    } ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{en-units.at(i,default:"")}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{linebreak()}))]}else{[]}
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
  let base=(paper:"a4",margin:(x:19mm,y:20mm),footer:none,numbering:none)
  let mast=context{
    if here().page()==1{
      let vol=g("volume")
      let iss=g("issue")
      let a=if vol!="" or iss!=""{[第 #vol 卷 第 #iss 期]}else{[]}
      let b=if vol!="" or iss!=""{[Vol. #vol, No. #iss]}else{[]}
      row(grid(columns:(1fr,2fr,1fr),align:(left,center,right),a,[稀　土],b),size:9pt,step:12pt)
      row(grid(columns:(1fr,2fr,1fr),align:(left,center,right),g("issue_date"),[Chinese Rare Earths],g("issue_date_en")),size:9pt,step:12pt)
      place(dy:13.7pt,line(length:100%,stroke:.75pt))
    }else{place(dy:54.3pt,line(length:100%,stroke:.75pt))}
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:7.5pt,step:11pt,head:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      field([作者简介：],if has("biography"){slots.biography}else{g("first_author")},size:7.5pt,step:11pt,head:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  let english={
    if g("title_en")!=""{v(10pt);row(g("title_en"),size:10.5pt,step:15.5pt,font:ens,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(emph(people(en:true)),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if en-units.any(x=>x!=""){row(emph(affiliations(en:true)),size:7.5pt,step:11.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
  }
  let front={
    if meta.title!=""{v(22pt);row(meta.title,size:22pt,step:27pt,font:zh-sans,centred:true,after:12pt)}
    if aa.len()>0{
      row(people(),size:14pt,step:18pt,font:fangsong,centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:14.5pt,font:zh,centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:9pt,step:13.5pt,font:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,font:zh)}
    let ids=(("classification",[中图分类号：]),("document_code",[文献标志码：]),("manuscript_no",[文章编号：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if ids.len()>0{row(ids.map(((k,t))=>[#t#g(k)]).join(h(.8em)),size:9pt,step:13.5pt,font:zh)}
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set columns(gutter:36pt)
  set page(..base,header:mast,header-ascent:0pt,columns:2)
  context{
    if measure(front,width:172mm).height < 155mm{
      place(top,scope:"parent",float:true,clearance:0pt,front)
      if not blind{place(bottom,scope:"parent",float:true,clearance:4pt,details)}
    }else{
      set page(..base,header:mast,header-ascent:0pt,columns:1)
      front
      if not blind{details}
      set page(..base,header:mast,header-ascent:0pt,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    a.map(str).join(".")
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:fangsong)
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh,weight:"bold")
  show heading.where(level:4):set text(size:10.5pt,font:zh)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:9pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:15pt)}
  if slots.bibliography not in (none,[]){
    row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold",centred:false)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let manual = slots.at("bib_manual", default: none)
    if manual != none {
      render-bib(manual, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
    if bb.len() > 0 {
      let translated = bb.map(e => {
        let pair = tr.find(k => k.first() == e.key)
        if e.lang == "zh" and pair != none {
          e.insert("body", [#e.body#linebreak()#text(pair.last(), font: ens)])
        }
        e
      })
      render-bib(oni-bib-default(mode: "grid", entries: translated),
        size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  place(bottom,scope:"parent",float:true,clearance:6pt,english)
}
