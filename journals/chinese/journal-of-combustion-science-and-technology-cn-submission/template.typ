#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  let translated(u)=raw.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{"，"}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #no(u). #if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let burgundy=rgb("#801b1b")
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>14pt{7pt}else{15pt-size},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:17.3mm,top:27.4mm,bottom:20mm),columns:2,numbering:"1",
    header:context {
      if counter(page).get().first()==1{
        align(left,text(font:zh-strong,size:13pt,fill:burgundy)[燃烧科学与技术])
        align(left,text(font:latin-serif,size:8pt,fill:burgundy)[Journal of Combustion Science and Technology])
      }else{
        set text(font:zh-serif,size:9pt)
        let short=if authors.len()>0{[#authors.first().name#if authors.len()>1{[等]}：#meta.title]}else{meta.title}
        if calc.odd(counter(page).get().first()){grid(columns:(1fr,auto),short,text(fill:burgundy)[燃烧科学与技术])}
        else{align(left,text(fill:burgundy)[燃烧科学与技术])}
        line(length:100%,stroke:.5pt+burgundy)
      }
    },
    footer:context {
      let n=counter(page).get().first()
      if n>1{align(if calc.odd(n){right}else{left},text(size:9pt)[— #n —])}
    })
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let front={
    row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,above:12pt,below:19pt,sticky:true)
    row(names(),size:12pt,pos:center,below:7pt,sticky:true)
    row(addresses(),font:zh-fangsong,pos:center,below:12pt)
    if ok(s("abstract")) or meta.keywords_list.len()>0 or ok(g("clc")) or ok(g("doc_code")){
      block(width:100%,fill:rgb("#f5e7d8"),stroke:(top:1pt+burgundy,bottom:.8pt+burgundy),inset:(x:7pt,y:7pt),{
        if ok(s("abstract")){row([#text(font:zh-strong)[摘 要：]#s("abstract")])}
        if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],above:5pt)}
        if ok(g("clc")) or ok(g("doc_code")){row([
          #if ok(g("clc")){[#text(font:zh-strong)[中图分类号：]#g("clc")]}
          #if ok(g("doc_code")){[　#text(font:zh-strong)[文献标志码：]#g("doc_code")]}
        ])}
      })
    }
    row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:14pt,below:8pt,sticky:true)
    row(names(en:true),size:11pt,font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),font:latin-serif,pos:center,below:12pt)
    if ok(s("abstract-en")){row([#strong[Abstract：]#s("abstract-en")],size:9.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords：]#meta.keywords_en_list.join("；")],size:9.5pt,font:latin-serif,above:5pt)}
  }
  let notes={
    if not meta.is_blind{
      if ok(g("funding")){row([基金项目：#g("funding")],size:8pt)}
      if ok(g("bio")){row([作者简介：#g("bio")],size:8pt)}
      let email=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
      let contact=if ok(g("corresponding")){g("corresponding")}else{email}
      if ok(contact){row([通信作者：#contact],size:8pt)}
      if ok(g("contact")){row([联系方式：#g("contact")],size:8pt)}
    }
  }
  if g("front_mode")=="separate"{
    page(columns:1,{
      front
      if ok(notes){v(12pt);line(length:38%,stroke:.5pt);notes}
    })
  }else{
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);notes
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular",fill:burgundy)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,fill:black)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[Introduction]){counter(heading).update(0)} else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){{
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
  if not meta.is_blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献：],size:12pt,font:zh-strong,above:8pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:5.5pt,hanging-indent:2em)
    }
  }
}
