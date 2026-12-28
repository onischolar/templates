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
    let current=a.affiliation_list.map(u=>u.name).filter(v=>v!="").dedup()
    if current.len()>0{current}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let allunits=aa.map(a=>a.affiliation_list).flatten()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{let match=allunits.find(a=>a.name==u and a.at("name_en",default:"")!="");if match!=none{match.name_en}else{en-units.at(i,default:"")}}else{u}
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
  let header=context{
    let p=here().page()
    let short=if g("short_title")!=""{g("short_title")}else{meta.title}
    move(dy:if p==1{-4.5pt}else{-5.5pt},{
      if p==1{
        row([湿法冶金],size:9pt,step:12.5pt,centred:true)
        v(2.6pt)
        row([Hydrometallurgy of China],size:9pt,step:12pt,font:ens,centred:true)
      }else if calc.even(p){
        row(grid(columns:(1.4fr,1.7fr,2.4fr),align:(left,center,right),str(p),[湿法冶金],[投稿网址：https://sfyj.cbpt.cnki.net]),size:8pt,step:11pt)
      }else{
        let text=if aa.len()>1{[#aa.first().name，等：#short]}else if aa.len()==1{[#aa.first().name：#short]}else{short}
        row(grid(columns:(.6fr,3.8fr,.6fr),align:(left,center,right),
            [],text,str(p)),size:9pt,step:12pt)
      }
    })
    block(width:100%,height:3pt,above:2pt,below:0pt)[
      #place(top + left,line(length:100%,stroke:1pt))
      #place(top + left,dy:2pt,line(length:100%,stroke:1pt))
    ]
    if p>1{v(12pt)}
  }
  let base=(paper:"a4",margin:25mm,header:header,header-ascent:-4pt,footer:none,numbering:none)
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:7.5pt,step:11pt,head:zh)
      field([修订日期：],g("revised_date"),size:7.5pt,step:11pt,head:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      field([第一作者简介：],if has("biography"){slots.biography}else{g("first_author")},size:7.5pt,step:11pt,head:zh)
      field([通信作者简介：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  let english={
    if g("title_en")!=""{v(10pt);row(g("title_en"),size:14pt,step:19pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:10.5pt,step:15pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
  }
  let front={
    if meta.title!=""{v(9pt);row(meta.title,size:22pt,step:27pt,font:zh-sans,w:"bold",centred:true,after:6pt)}
    if aa.len()>0{
      row(people(),size:10.5pt,step:14.5pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:14.5pt,font:zh,centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:9pt,step:13.5pt,font:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,font:zh)}
    let ids=(("classification",[中图分类号：]),("document_code",[文献标志码：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if ids.len()>0{row(ids.map(((k,t))=>[#t#g(k)]).join(h(.8em)),size:10.5pt,step:15pt,font:zh-kai)}
    english
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    a.map(str).join(".")
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh-sans)
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:4):set text(size:10.5pt,font:zh)
  show heading.where(level:1):set par(leading:6pt,spacing:6pt)
  show heading.where(level:2):set par(leading:5.25pt,spacing:5.25pt)
  show heading.where(level:3):set par(leading:3.15pt,spacing:3.15pt)
  show heading.where(level:4):set par(leading:3.15pt,spacing:3.15pt)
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
  if has("appendix"){
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:15pt)}
  if slots.bibliography not in (none,[]){
    row([参考文献：],size:12pt,step:18pt,font:zh-sans,w:"bold",centred:false)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
      let translated = bb.map(e => {
        let pair = tr.find(k => k.first() == e.key)
        if e.lang == "zh" and pair != none {
          e.insert("body", [#e.body#linebreak()#text(pair.last(), font: ens)])
        }
        e
      })
      body = slots.at("bib_manual", default: none) + oni-bib-default(mode: "grid", entries: translated)
    }
    render-bib(body,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
