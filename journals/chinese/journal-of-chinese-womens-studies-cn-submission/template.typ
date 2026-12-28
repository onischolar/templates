#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let records=au.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let x=records.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if x!=none{x.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units)
      .dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if ids.len()>0{super(ids.join(","))}]
  }
  let width=170mm
  let gutter=18pt
  let size=10.3pt
  let pitch=17.9pt
  let lead=pitch - size
  let row(c,fs:size,pp:pitch,font:zh-serif,weight:"regular",where:left,style:"normal",above:0pt,below:0pt)={
    block(width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pp - fs,spacing:pp - fs,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:210mm,height:285mm,
    margin:(x:20mm,top:80pt,bottom:67pt),columns:2,header:none,
    footer-descent:35%,footer:context{
      let n=counter(page).get().first()+calc.max(0,g("start_page")-1)
      set par(first-line-indent:0pt)
      align(if calc.odd(n){right}else{left},text(font:latin-serif,size:9pt,str(n)))
    })
  set columns(gutter:gutter)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let front={
    set par(first-line-indent:0pt)
    set text(size:7.8pt)
    grid(columns:(1fr,auto,1fr),align:(left,center,right),row-gutter:5pt,
      [#if has(g("year")){[#g("year") 年]} #if has(g("month")){[#g("month") 月]}],
      [妇女研究论丛],
      text(font:latin-serif,[#g("month_en") #g("year")]),
      [#if has(g("issue")){[第 #g("issue") 期]} #if has(g("serial")){[总第 #g("serial") 期]}],
      text(font:latin-serif,[Journal of Chinese Women's Studies]),
      text(font:latin-serif,[#if has(g("issue")){[No. #g("issue")]} #if has(g("serial")){[Ser. No. #g("serial")]}]))
    line(length:100%,stroke:.55pt)
    v(33pt)
    row([#meta.title#if named and has(g("funding")){super("*")}],fs:17pt,pp:23pt,
      font:zh-serif,weight:"bold",where:center,below:if has(g("subtitle")){5pt}else{18pt})
    if has(g("subtitle")){row([——#g("subtitle")],fs:13.7pt,pp:18pt,where:center,below:18pt)}
    if au.len()>0{
      row(au.map(a=>author(a)).join("　　"),fs:12pt,pp:16pt,where:center,below:4pt)
      if units.len()>0{
        row([( #units.enumerate().map(((i,u))=>[#(i+1). #u]).join("；") )],
          fs:9pt,pp:13pt,where:center,below:20pt)
      }
    }
    pad(x:12pt,{
      if meta.keywords_list.len()>0{
        row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:8.8pt,pp:14pt)
      }
      if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],fs:8.8pt,pp:14pt)}
      let marks=(
        if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
        if has(g("document_code")){[文献标识：#g("document_code")]}else{[]},
        if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
      ).filter(has)
      if marks.len()>0{row(marks.join(h(1.5em)),fs:8.8pt,pp:14pt)}
    })
    if has(g("title_en")){row(g("title_en"),font:latin-serif,fs:12pt,pp:17pt,weight:"bold",where:center,above:24pt,below:3pt)}
    if has(g("subtitle_en")){row([—#g("subtitle_en")],font:latin-serif,fs:11pt,pp:16pt,weight:"bold",where:center,below:5pt)}
    let eng=au.filter(a=>has(a.at("name_en",default:none)))
    if eng.len()>0{
      row(eng.map(a=>author(a,en:true)).join("　"),font:latin-serif,fs:9pt,pp:13pt,where:center,below:2pt)
      let english=units.enumerate().filter(((i,u))=>has(en-unit(u)))
      if english.len()>0{
        row([( #english.map(((i,u))=>[#(i+1). #en-unit(u)]).join("; ") )],
          font:latin-serif,fs:8.8pt,pp:13pt,style:"italic",where:center,below:14pt)
      }
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:8.8pt,pp:14pt)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:8.8pt,pp:14pt)}
  }
  let notes={
    if named and has(g("first_author")){row([#text(font:zh-strong)[作者简介：]#g("first_author")],fs:8.8pt,pp:13.5pt)}
    if named and has(g("funding")){row([\*#text(font:zh-strong)[基金项目：]#g("funding")],fs:8.8pt,pp:13.5pt)}
  }
  context{
    if measure(front,width:width).height + measure(notes,width:width).height < 620pt{
      place(top,scope:"parent",float:true,clearance:14pt,front)
      if has(notes){place(bottom,scope:"parent",float:true,clearance:10pt,{line(length:30%,stroke:.5pt);notes})}
    }else{
      set page(columns:1)
      front
      if has(notes){line(length:30%,stroke:.5pt);notes}
      pagebreak(weak:true)
    }
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  })
  show heading:set text(font:zh-strong,size:size,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading:h=>pad(left:2em,h)
  set footnote(numbering:"①")
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(scope:"column"):f=>{place.flush();f}
  set figure(gap:4pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
    set text(font:zh-strong,size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set table(align:left+top,inset:(x:2.5pt,y:3pt),stroke:(x,y)=>(left:if x>0{.35pt}else{none},
    right:none,top:.35pt,bottom:.35pt))
  show table:set text(size:8.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let first-key=label("women-studies-table-"+str(no))
      let attrs=t.fields()
      let cells=attrs.remove("children")
      let head=cells.first()
      let n=t.columns.len()
      let title=table.cell(colspan:n,inset:0pt,stroke:none,fill:none,context{
        let old=query(first-key).at(0,default:none)
        let start=if old==none{f.location().position()}else{old.location().position()}
        let now=here().position()
        let continued=now.page>start.page or (page.columns>1 and f.scope!="parent" and start.x < 105mm and now.x > 105mm)
        if continued{pad(bottom:4pt,align(right,text(font:zh-strong,size:8.8pt)[续表]))}
      })
      let newt=if head.func()==table.header{table(..attrs,table.header(repeat:true,title,..head.children),..cells.slice(1))}
        else{table(..attrs,..cells)}
      let tail=bits.slice(1).join()
      let translated={
        show block.where(above:.35em):it=>if it.body.func()!=align{align(center,it.body)}
        tail
      }
      let notes={
        show block.where(above:.35em):it=>if it.body.func()==align{it}
        tail
      }
      let content={
        block(width:100%,sticky:true,above:6pt,below:3pt,{
          [#metadata(none)#first-key#f.caption]
          translated
        })
        align(center,newt)
        notes
      }
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,content)
      }else{
        show block:set block(breakable:true)
        content
      }
    }
  }
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){{
      let ap-content=s("appendix")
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  let references={
    if has(s("bibliography")){
      block(sticky:true,row([[参考文献]],font:zh-strong,fs:10.3pt,where:center,above:4pt))
      if has(g("reference_text")) and slots.bib_entries.len()>0{
        let edits=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
        let entries=slots.bib_entries.map(e=>{
          let edit=edits.find(x=>x.first()==e.key)
          if edit!=none{e.body=text(edit.last())}
          e
        })
        let manual=slots.at("bib_manual",default:none)
        if has(manual){render-bib(manual,size:8.8pt,leading:4.7pt)}
        render-bib(oni-bib-default(entries:entries),size:8.8pt,leading:4.7pt)
      }else{render-bib(s("bibliography"),size:8.8pt,leading:4.7pt)}
    }
    if has(g("editor")){row([责任编辑：#g("editor")],fs:8.8pt,pp:14pt,font:zh-strong,where:right,above:6pt)}
  }
  if has(references){
    context{
      if measure(references,width:width).height < 570pt{
        place(bottom,scope:"parent",float:true,clearance:12pt,references)
      }else{
        set page(columns:1)
        references
      }
    }
  }
}
