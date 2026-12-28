#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    if v!=""{v.split("｜").filter(s=>s!="")}else{a.affiliation_list.map(u=>u.name).filter(x=>x!="")}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{en-units.at(i,default:"")}else{u}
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
  let named-info=(has("biography") or g("first_author")!="" or g("correspondence")!="" or g("funding")!="") and not blind
  let base=(paper:"a4",margin:(x:20mm,top:25mm,bottom:16mm),numbering:none,footer:none)
  let header=context{
    let vol=g("volume")
    let p=here().page()
    if p>1{
      let name=if g("short_title")!=""{g("short_title")}else{meta.title}
      let middle=if calc.even(p){[安全与环境工程]}else if aa.len()>0{[#aa.first().name#if aa.len()>1{[等]}：#name]}else{name}
      row(grid(columns:(.55fr,3fr,.55fr),align:(left,center,right),str(p),middle,if vol!=""{[第 #vol 卷]}else{[]}),size:9pt,step:12pt)
      v(4pt)
      line(length:100%,stroke:.55pt)
    }
  }
  let details={
    if named-info{
      line(length:25%,stroke:.45pt)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      if has("biography"){field([第一作者简介：],slots.biography,size:7.5pt,step:11pt,head:zh)}
      else{field([第一作者简介：],g("first_author"),size:7.5pt,step:11pt,head:zh)}
      field([通讯作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  let front={
    let issue=g("issue")
    let vol=g("volume")
    let date=g("issue_date")
    v(6.8pt)
      row(grid(columns:(1fr,2.5fr,1fr),align:(left,center,right),
        if vol!="" or issue!=""{[第 #vol 卷 第 #issue 期]}else{[]},[安全与环境工程],
        if vol!="" or issue!=""{[Vol. #vol No. #issue]}else{[]}),size:9pt,step:12pt)
      row(grid(columns:(1fr,2.5fr,1fr),align:(left,center,right),date,[Safety and Environmental Engineering],[]),size:9pt,step:12pt,font:ens)
      v(4pt)
      block(width:100%,height:2pt,above:0pt,below:0pt,{
        place(top,line(length:100%,stroke:.55pt))
        place(top,dy:1.5pt,line(length:100%,stroke:.55pt))
      })
    v(21pt)
    if meta.title!=""{row(meta.title,size:22pt,step:26pt,font:zh-sans,w:"bold",centred:true,after:6pt)}
    if aa.len()>0{
      row(people(),size:14pt,step:18pt,font:zh-kai,w:"bold",centred:true)
      if units.len()>0{row(affiliations(),size:7.5pt,step:12pt,centred:true)}
    }
    if has("abstract"){field([摘　要：],slots.abstract,size:9pt,step:14pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:14pt,head:zh)}
    let id=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("doi",[DOI：])).filter(((k,t))=>g(k)!="")
    if id.len()>0{row(id.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:14pt)}
    if g("title_en")!=""{
      v(18pt)
      row(g("title_en"),size:14pt,step:18pt,font:ens,w:"bold",centred:true)
    }
    if pv("authors_en")!=""{row(people(en:true),size:10.5pt,step:15pt,font:ens,centred:true)}
    if pv("units_en")!=""{row(affiliations(en:true),size:7.5pt,step:12pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:14pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:14pt,font:ens,head:ens)}
    v(6pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set columns(gutter:20pt)
  set page(..base,header:header,header-ascent:4.25mm,columns:2)
  context{
    let h=measure(front,width:170mm).height
    let dh=if named-info{measure(details,width:170mm).height}else{0pt}
    if h + dh < 155mm {
      place(top,scope:"parent",float:true,dy:-5mm,clearance:0pt,front)
      if named-info{place(bottom,scope:"parent",float:true,clearance:4pt,details)}
    }else{
      set page(..base,margin:(x:20mm,top:20mm,bottom:16mm),header:header,header-ascent:4.25mm,columns:1)
      front
      if named-info{details}
      set page(..base,header:header,header-ascent:4.25mm,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set text(font:zh,size:10.5pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:zh)
  show figure.caption.where(kind:table):set text(weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:3pt,y:2.5pt),stroke:none)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns",default:hd.children.len()),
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:16pt,head:zh)}
  if slots.bibliography not in (none,[]){
    block(sticky:true,above:8pt,below:8pt,text([参考文献：],size:10.5pt,weight:"bold"))
    render-bib(slots.bibliography,size:9pt,leading:7pt,entry-spacing:7pt)
  }
}
