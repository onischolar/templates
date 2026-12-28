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
  // The author editor exposes the structured affiliation list.  Number and
  // deduplicate its true names; legacy explicitly supplied rows are fallback only.
  let unit-rows=pv("author_units").split("\n")
  let all-units=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let rows=aa.enumerate().map(((i,a))=>{
    let actual=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x not in ("",none)).dedup()
    let v=unit-rows.at(i,default:"")
    if actual.len()>0{actual}else if v!=""{v.split("｜").filter(s=>s!="").dedup()}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let legacy-units=unit-rows.map(v=>v.split("｜").filter(x=>x!="")).flatten().dedup()
  let translated(u,i)={
    let actual=all-units.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"") not in (none,""))
    if actual!=none{actual.name_en}else if legacy-units.len()==0{en-units.at(i,default:"")}else if u in legacy-units{en-units.at(legacy-units.position(x=>x==u),default:"")}else{""}
  }
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{let n=a.at("name_en",default:"");if n not in ("",none){n}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[#n]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{translated(u,i)}else{u}
      if v==""{[]}else [#v]
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join([；]))]}else{[]}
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
  let base=(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:line(length:100%,stroke:.5pt),header-ascent:6.05mm,numbering:"1",number-align:center+bottom)
  let details={
    if not blind{
      field([项目资助：],g("funding"),size:7.5pt,step:11pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:7.5pt,step:11pt,head:zh)
    }
  }
  let front={
    if meta.title!=""{row(meta.title,size:22pt,step:27pt,font:zh-sans,w:"bold",centred:true,after:12pt)}
    if g("subtitle")!=""{row([——#g("subtitle")],size:14pt,step:18pt,font:zh-sans,w:"bold",centred:true)}
    if aa.len()>0{
      row([#people()#if not blind and (g("funding")!="" or has("biography") or g("first_author")!=""){footnote(details)}],size:14pt,step:18pt,font:zh-sans,w:"bold",centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:14pt,font:zh,centred:true)}
    }
    if has("abstract"){field([摘要：],slots.abstract,size:10.5pt,step:14pt,font:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("，"),size:10.5pt,step:15.75pt,font:zh-kai)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标识码：])).filter(((k,n))=>g(k)!="")
    if tags.len()>0{row(tags.map(((k,n))=>[#n#g(k)]).join(h(.6em)),size:10.5pt,step:14pt)}
    if not blind and g("doi")!=""{row([DOI：#g("doi")],size:10.5pt,step:14pt,font:ens)}

    v(7pt)
  }
  let english={
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:12pt,step:16pt,font:ens,w:"bold",centred:true)}
    if g("subtitle_en")!=""{row([——#g("subtitle_en")],size:10.5pt,step:14pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,w:"bold",centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:7.5pt,step:11pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:7.5pt,step:11pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:7.5pt,step:11pt,font:ens,head:ens)}
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set page(..base)
  front
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()==1{numbering("一、",a.last())}else if a.len()==2{numbering("1.",a.last())}else if a.len()==3{[（#a.last()）]}else{numbering("①",a.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt,font:zh-sans)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh-sans)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:10.5pt,font:zh-sans)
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
  if not blind and has("acknowledgements"){field([志谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:14pt,step:18pt,font:zh-sans,w:"bold"))
    set text(size:9pt,font:zh)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    slots.bibliography
  }
  v(10pt)
  english
}
