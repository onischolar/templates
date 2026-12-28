#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  let emit-auto = other-style and slots.bib_entries.len() > 0
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],[ ])
  let row(c,font:zh-serif,size:10pt,pitch:15.1pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  let units=au.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let num=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let issue=[#if has(g("year")){[ #g("year") 年]}#if has(g("issue")){[第 #g("issue") 期]}]
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:25mm,top:33mm,bottom:29mm),
    columns:2,header-ascent:10pt,header:context{
      set text(font:zh-serif,size:8.5pt)
      let n=num+counter(page).get().first()-1
      if calc.odd(n){align(right,[#short　· #n ·])}
      else{align(left,[· #n · 中国音乐学（季刊）#issue])}
      v(3pt)
      line(length:100%,stroke:.35pt)
    })
  set columns(gutter:11pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let front={
    if au.len()>0{row([□ #au.map(a=>a.name).join("　")],font:zh-strong,size:12pt,pitch:18pt,above:21pt,below:38pt,sticky:true)}
    row(meta.title,font:zh-strong,size:27pt,pitch:34pt,below:37pt,sticky:true)
    pad(x:20pt,{
      if has(s("abstract")){
        row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,size:9pt,pitch:15.1pt)
      }
      if meta.keywords_list.len()>0{
        row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt)
      }
      if has(g("doi")){row([DOI:#g("doi")],font:zh-kai,size:9pt)}
    })
  }
  let bio=if named and au.len()>0{
    let entries=au.map(a=>{
      let u=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      let v=(a.at("biography",default:""),u.join("、"),a.at("email",default:"")).filter(has)
      if v.len()>0{[#a.name，#v.join("，")]}
    }).filter(has)
    if has(g("bio")) or entries.len()>0 or has(g("author_contact")) or has(g("funding")){
      row([#text(font:zh-strong)[作者简介：]#if has(g("bio")){g("bio")}else{entries.join("；")}],
        font:zh-kai,size:10pt,pitch:15.1pt)
      if has(g("author_contact")){row([通讯：#g("author_contact")],font:zh-kai,size:9pt)}
      if has(g("funding")){row([基金项目：#g("funding")],font:zh-kai,size:9pt)}
    }
  }
  context{
    if query(footnote).len()==0 and measure(front,width:453pt).height+measure(bio,width:220pt).height < 535pt{
      place(top,scope:"parent",float:true,clearance:24pt,front)
      if has(bio){place(bottom,scope:"parent",float:true,clearance:12pt,
        block(width:100%,align(right,block(width:49%,bio))))}
    }else{
      set page(columns:1)
      front
      if has(bio){bio}
      pagebreak(weak:true)
    }
  }
  set heading(numbering:(..ns)=>{
    let v=ns.pos()
    if v.len()==1{numbering("一、",v.last())}
    else if v.len()==2{numbering("（一）",v.last())}
    else if v.len()==3{numbering("1.",v.last())}
    else{numbering("（1）",v.last())}
  })
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  let bib-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and it.dest in bib-targets{it.body}else{it}
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}
    else if n>=21 and n<=35{str.from-unicode(12860+n)}
    else if n>=36 and n<=50{str.from-unicode(12941+n)}
    else{numbering("(1)",n)}
  set footnote.entry(separator:line(length:85pt,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  set math.equation(numbering:"(1)")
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
  let manual=s("bib_manual")
  if emit-auto{parbreak();slots.at("bibliography",default:none)}else if has(manual){footnote(manual)}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(columns:1)
    pagebreak(weak:true)
    row(g("title_en"),font:latin-serif,size:16pt,pitch:22pt,weight:"bold",sticky:true)
    row(au.map(a=>a.at("name_en",default:"")).filter(has).join(", "),font:latin-serif)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
