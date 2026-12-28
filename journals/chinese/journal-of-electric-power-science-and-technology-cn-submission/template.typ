#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      p.words
      align(center,p.captions)
    })
    let note=if p.note!=none{
      block(width:100%,above:2pt,align(left,text(size:7.5pt,p.note)))
    }
    if p.above{cap;align(center,p.body);note}else{align(center,p.body);cap;note}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let en-unit(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}#if ids(a).len()>0{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1). #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:56.7pt,top:87.9pt,bottom:51.05pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,fs:8pt,face:zh-serif,where:left,gap:3pt,weight:"regular",inset:0pt,pitch:16pt)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,fs:22pt,face:zh-strong,where:center,weight:"regular",gap:9pt,pitch:29pt)
    if authors.len()>0{row(names(),fs:14pt,where:center,face:zh-fangsong,pitch:20pt,gap:4pt)}
    if units.len()>0{row([（#addresses()）],fs:7.5pt,where:center,pitch:16pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:9pt,inset:21pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关 键 词：]#meta.keywords_list.join("；")],fs:9pt,inset:21pt)}
    if (("classification","doi","article_number").any(k=>has(get(k)))){
      row([
        #if has(get("doi")){[#strong[DOI:] #get("doi")　]}
        #if has(get("classification")){[#strong[中图分类号：]#get("classification")　]}
        #if has(get("article_number")){[#strong[文章编号：]#get("article_number")]}
      ],fs:9pt,inset:21pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,where:center,weight:"bold",gap:8pt,pitch:18pt)}
    if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),fs:10.5pt,face:latin-serif,where:center,pitch:15.75pt)}
    if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],fs:7.5pt,face:latin-serif,where:center,pitch:16pt)}
    if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],fs:9pt,face:latin-serif,inset:21pt,pitch:16pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:9pt,face:latin-serif,inset:21pt,pitch:16pt)}
  }
  let note-list=()
  if authors.len()>0{
    let dates=(("received","收稿日期"),("revised","修订日期")).filter(((k,_))=>has(get(k))).map(((k,label))=>[#label：#get(k)])
    if dates.len()>0{note-list.push(dates.join([；]))}
    for (key,label) in (("funding","基金项目"),("corresponding","通信作者")){
      if has(get(key)){note-list.push([#label：#get(key)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){note-list.push([#a.name　E-mail: #a.email])}
    }
  }
  let notes={
    if note-list.len()>0{
      line(length:30%,stroke:.5pt)
      for n in note-list{row(n,fs:7.5pt,pitch:12pt,gap:1pt)}
    }
  }
  // The full-width front matter must remain pageable for a long abstract.
  context{
    let full=481.9pt
    if measure(front,width:full).height+measure(notes,width:full).height > 600pt{
      set page(..frame,columns:1)
      if note-list.len()>0 and measure(notes,width:full).height < 200pt{
        place(bottom,float:true,clearance:8pt,notes)
        front
      }else{
        front
        notes
      }
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if note-list.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  show heading.where(level:1): h => {
    if h.body in ([引言],[引 言],[引　言]) {
      counter(heading).update(0)
    } else { h }
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6.5pt,below:6.5pt)
  set table(align:left+top)
  show table.cell:set text(size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.25pt,spacing:3.25pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){{
      let ap-content=slot("appendix")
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
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt,pitch:15.75pt)}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,sticky:true,above:6pt,below:4pt,align(left,text(font:zh-strong,size:9pt)[参考文献：]))
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:8pt,top-edge:8pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:8pt,leading:4pt,hanging-indent:2em)}
  }
  if not meta.is_blind and has(get("contact_address")) {
    row([联系人及邮寄地址：#get("contact_address")],fs:9pt,pitch:14pt)
  }
}
