#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let p(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-unit(u)={
    let hit=raw.find(x=>x.name==u and p(x.at("name_en",default:"")))
    if hit!=none{hit.name_en}else{""}
  }
  let author(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else if a.name.clusters().len()==2{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let full(c,font:zh-serif,size:9pt,pitch:14pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:0pt,header:none,footer:none)
  // The editorial office requires the actual self-check form, not a fabricated
  // ticked checklist. A user may attach their completed one-page document.
  if named and p(g("self_check_pdf")){
    oni-embed-pdf-pages(g("self_check_pdf"),pages:(1,))
    counter(page).update(1)
  }
  let title=if p(g("running_title")){g("running_title")}else{meta.title}
  let vol=if p(g("volume")) and p(g("issue")){[第 #g("volume") 卷第 #g("issue") 期]}else{[]}
  let vol-en=if p(g("volume")) and p(g("issue")){[Vol. #g("volume"), No. #g("issue")]}else{[]}
  let date=if p(g("year")) and p(g("month")){[#g("year") 年 #g("month") 月]}else{[]}
  let date-en=if p(g("year")) and p(g("month_en")){[#g("month_en"), #g("year")]}else{[]}
  let frame=(paper:"a4",margin:(x:56.6pt,top:70.2pt,bottom:38.5pt),header-ascent:2pt,footer:none,header:context{
    set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    let n=counter(page).get().first()
    if n==1{
      move(dy:4.25pt,block(width:100%,{
        grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),text(size:7.6pt,vol),text(font:zh-sans,weight:"bold",size:14pt)[数 学 教 育 学 报],text(font:latin-serif,size:7.6pt,weight:"bold",vol-en))
        v(5.1pt)
        grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),text(size:7.6pt,date),text(font:latin-serif,size:9pt,weight:"bold")[JOURNAL OF MATHEMATICS EDUCATION],text(font:latin-serif,size:7.6pt,weight:"bold",date-en))
        v(4.9pt);line(length:100%,stroke:1.4pt);v(1.75pt);line(length:100%,stroke:.7pt)
      }))
    }else{
      move(dy:if calc.odd(n){-16.8pt}else{-15.8pt},block(width:100%,{
      if calc.odd(n){
        let prefix=if named and au.len()>0{[#au.first().name#if au.len()>1{[，等]}：]}else{[]}
        let chars=title.clusters()
        let count=calc.min(chars.len(),36)
        let candidate(k)=[#prefix#chars.slice(0,k).join()#if k < chars.len(){[…]}]
        while count > 1 and measure(candidate(count)).width > 300pt{count -= 1}
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),if p(g("issue")){[第 #g("issue") 期]}else{[]},candidate(count),str(n))
      }else{
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),str(n),[数 学 教 育 学 报],if p(g("volume")){[第 #g("volume") 卷]}else{[]})
      }
      v(if calc.odd(n){5.1pt}else{6.1pt});line(length:100%,stroke:.5pt)
      }))
    }
  })
  set page(..frame,columns:1)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:5pt,below:5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:9pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(size:7.6pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.4pt,spacing:3.4pt)
  let front=block(width:100%,{
    v(20.6pt)
    full(meta.title,size:22pt,pitch:31.9pt,where:center,weight:"bold",below:15.8pt)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-kai,size:12pt,pitch:18pt,where:center,below:11.2pt)}
    if units.len()>0{full([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1)．]}#u]).join("；")）],font:zh-fangsong,size:9pt,pitch:20.1pt,where:center,below:18.2pt)}
    if p(s("abstract")){full([#h(2em)#strong[摘　要：]#s("abstract")],size:9pt,pitch:14pt,below:5pt)}
    if meta.keywords_list.len()>0{full([#h(2em)#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:14pt,below:5pt)}
    let codes=()
    if p(g("clc")){codes.push([#strong[中图分类号：]#g("clc")])}
    if p(g("document_code")){codes.push([#strong[文献标识码：]#g("document_code")])}
    if p(g("article_number")){codes.push([#strong[文章编号：]#g("article_number")])}
    if codes.len()>0{full([#h(2em)#codes.join("　")],size:9pt,pitch:14pt,below:5pt)}
    if p(g("citation_line")){full([#h(2em)#strong[引用格式：]#g("citation_line")],size:9pt,pitch:14pt,below:5pt)}
  })
  let bio=if p(g("first_bio")){g("first_bio")}else if au.len()>0{let a=au.first(); (a.name,a.at("biography",default:"")).filter(p).join("，")}else{[]}
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let contact=if p(g("corresponding")){g("corresponding")}else if ca.len()>0{ca.map(a=>a.name).join("，")}else{[]}
  let has-notes=p(g("received")) or named and (p(g("funding")) or p(bio) or p(contact))
  // Source footnote bottom inset, measured from source page 1.
  let notes=block(width:100%,inset:(bottom:6.1pt),{
    if p(g("received")){full([#strong[收稿日期：]#g("received")],size:7.6pt,pitch:11pt,below:3.4pt)}
    if named and p(g("funding")){full([#strong[基金项目：]#g("funding")],size:7.6pt,pitch:11pt,below:3.4pt)}
    if named and (p(bio) or p(contact)){full([#strong[作者简介：]#bio#if p(contact){[．#contact 为本文通讯作者．]}],size:7.6pt,pitch:11pt)}
  })
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,{
    set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt);c
  }))
  show figure.where(kind:image):set block(above:7pt,below:7pt)
  set table(align:left+top,stroke:none,inset:(x:2pt,y:2pt))
  show table:set text(size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.7pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.7pt))
    }else{t}
  }
  show figure.where(kind:table):f=>context{
    if f.scope=="parent" and f.placement!=none{
      let c=block(width:100%,breakable:false,{
        if f.caption!=none{block(width:100%,sticky:true,below:f.gap,f.caption)}
        set align(center);f.body
      })
      place(top,scope:"parent",float:true,clearance:6pt,c)
    }else{
      show block:set block(breakable:true)
      if f.caption!=none{block(width:100%,sticky:true,below:f.gap,f.caption)}
      set align(center);f.body;v(7pt)
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let main()={
    s("body")
    let render-appendix(doc) = {
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if p(s("appendix")){ render-appendix(s("appendix")) }
    if named and p(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  }
  set page(..frame,columns:2)
  place(top,scope:"parent",float:true,clearance:8pt,front)
  if has-notes{place(bottom,scope:"parent",float:true,clearance:10pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
  main()
  let endmatter={
    // A full-width bibliography follows the two-column text.
    if p(s("bibliography")) or slots.bib_entries.len()>0 or p(g("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
      if p(s("bibliography")) or slots.bib_entries.len()>0{
        full([［参 考 文 献］],font:zh-sans,size:9pt,weight:"bold",where:center,above:10pt,below:10pt,sticky:true)
        pad(left:18pt,render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:20pt))
      }
      if p(g("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
        full(g("title_en"),font:latin-serif,size:10.5pt,weight:"bold",where:center,above:10pt,below:6pt,sticky:true)
        let ns=au.filter(a=>p(a.at("name_en",default:""))).map(a=>author(a,en:true))
        if ns.len()>0{full(ns.join(", "),font:latin-serif,size:9pt,where:center,below:5pt)}
        let un=units.map(en-unit).filter(p)
        if un.len()>0{full([(#un.enumerate().map(((i,u))=>[#if un.len()>1{[#(i+1). ]}#u]).join("; "))],font:latin-serif,size:8.5pt,pitch:12pt,where:center,below:7pt)}
        if p(s("abstract-en")){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:14pt)}
        if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14pt)}
      }
    }
    if named{
      let contacts=(("contact_address","通讯地址："),("contact_phone","联系电话："),("contact_email","E-mail: ")).filter(((k,l))=>p(g(k)))
      if contacts.len()>0{full(contacts.map(((k,l))=>[#strong(l)#g(k)]).join("；"),size:9pt,above:7pt)}
    }
  }
  context{
    if measure(endmatter,width:210mm - 2 * 56.6pt).height > 297mm - 70.2pt - 38.5pt{set page(..frame,columns:1);endmatter}
    else if p(endmatter){place(bottom,scope:"parent",float:true,clearance:8pt,endmatter)}
  }
}
