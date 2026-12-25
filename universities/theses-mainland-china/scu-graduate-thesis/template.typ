#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let names=if name==""{()}else{(name,)}
  let doctor=g("degree")=="doctor"
  let degree=if doctor{"博士"}else{"硕士"}
  let degree-en=if doctor{"Doctoral Dissertation"}else{"Master's Thesis"}
  let a4=g("paper_size")=="a4"
  let sheet=(width:if a4{210mm}else{185mm},height:if a4{297mm}else{260mm},margin:(x:if a4{32.5mm}else{20mm},top:if a4{41mm}else{22.5mm},bottom:if a4{41mm}else{22.5mm}))
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let children=seq(slots.body)
  let has-headings=children.any(x=>x!=none and x.func()==heading)
  let work=children.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let center-text(t,size:15pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none and t.caption!=none{
      center-text([#t.supplement #numbering(t.numbering,..t.counter.at(t.location()))#h(.5em)#t.caption.body（续）],font:zh-sans,size:10.5pt,bold:true)
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:8pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:8pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:zh-serif,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
    v(14mm)
    center-text([四川大学],size:24pt)
    v(10pt)
    center-text([#(degree + "学位论文")],size:24pt)
    v(31mm)
    let field(val)=block(width:100%,inset:(x:3pt,bottom:3pt),stroke:(bottom:.5pt),align(left,val))
    grid(columns:(19mm,1fr),align:(left+top,left+top),row-gutter:4pt,[题　目],field(text(meta.title,size:16pt)))
    if not meta.is_blind and (name!="" or g("department")!="" or g("major")!="" or g("supervisor")!=""){
      v(15mm)
      grid(columns:(17mm,1fr,22mm,1fr),align:(left+top,left+top,left+top,left+top),[作　者],field(name),[完成日期],field(g("date")))
      v(23mm)
      let vals=(([培养单位],g("department")),([指导教师],g("supervisor")),([专　　业],g("major")),([研究方向],g("direction")),([授予学位日期],g("award_date")))
      grid(columns:(29mm,1fr),row-gutter:15pt,column-gutter:2mm,align:(left+top,left+top),..vals.map(((k,v))=>(k,field(v))).flatten())
    }
  })
  if not meta.is_blind and (g("title_en")!="" and (name!="" or has("abstract-en"))){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(font:latin-serif,size:12pt,lang:"en")
      set par(first-line-indent:0pt,leading:6pt)
      center-text([Sichuan University],font:latin-serif,size:22pt)
      v(10pt)
      center-text(degree-en,font:latin-serif,size:20pt)
      v(32mm)
      center-text(g("title_en"),font:latin-serif,size:18pt,bold:true)
      v(22mm)
      let vals=(([Author:],g("author_en")),([School:],g("department_en")),([Major:],g("major_en")),([Supervisor:],g("supervisor_en")),([Date:],g("date_en")))
      for (k,val) in vals{if val!=""{grid(columns:(26mm,1fr),align:(left+top,left+top),k,val);v(12pt)}}
    })
  }
  if not meta.is_blind and (name!="" or has("declaration") or has("authorization")){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(size:12pt,font:zh-serif)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
      center-text([声　明],size:16pt)
      v(12pt)
      if has("declaration"){s("declaration")}else{
        [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得四川大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
        parbreak()
        [本学位论文成果是本人在四川大学读书期间在导师指导下取得的，论文成果归四川大学所有，特此声明。]
      }
      let sign()={
        v(10pt)
        align(center,[作者签名：#h(15mm) 导师签名：#h(15mm)])
        v(8pt)
        center-text([年　月　日],size:12pt)
      }
      sign()
      v(14pt)
      center-text([学位论文使用授权书],size:16pt)
      v(12pt)
      if has("authorization"){s("authorization")}else{
        [本学位论文作者完全了解四川大学有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或相关机构送交论文的原件、复印件和电子版，允许论文被查阅和借阅。本人授权四川大学将本学位论文的全部或部分内容编入有关数据库进行信息技术服务，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并用于学术活动。]
        parbreak()
        [（涉密学位论文在解密后适用于本授权书）]
      }
      sign()
    })
  }
  let fronthead=block(width:100%,{
    center-text([#("四川大学" + degree + "学位论文")],size:10.5pt,font:zh-sans)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  if has("abstract") or has("abstract-en") or has-headings{
    set page(..sheet,header:none,footer:context align(center,text(counter(page).display("I"),size:9pt)),numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      v(24pt)
      center-text(meta.title,size:18pt)
      v(14pt)
      if g("major")!=""{center-text([#g("major") 专业],size:12pt)}
      if not meta.is_blind and (name!="" or g("supervisor")!=""){
        v(14pt)
        align(center,[
          #text([研究生],font:zh-sans) #text(name,font:zh-kai)
          #h(1em) #text([指导教师],font:zh-sans) #text(g("supervisor"),font:zh-kai)
        ])
      }
      v(26pt)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(8pt)
        [#text([关键词：],font:zh-sans)#meta.keywords_list.join("　")]
      }
      if has("abstract-en") or has-headings{next()}
    }
    if has("abstract-en"){
      set text(font:latin-serif,size:12pt,lang:"en")
      v(24pt)
      center-text(g("title_en"),size:18pt,font:latin-serif)
      v(14pt)
      if g("major_en")!=""{center-text(g("major_en"),size:12pt,font:latin-serif)}
      if not meta.is_blind and (g("author_en")!="" or g("supervisor_en")!=""){
        v(14pt)
        center-text([Graduate student: #g("author_en") #h(1em) Supervisor: #g("supervisor_en")],size:12pt,font:latin-serif)
      }
      v(26pt)
      center-text([Abstract],size:15pt,font:latin-serif,bold:true)
      v(8pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        v(8pt)
        [*Keywords:* #meta.keywords_en_list.join("; ")]
      }
      if has-headings{next()}
    }
    if has-headings{
      center-text([目　录],size:16pt,font:zh-sans,bold:true)
      v(20pt)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      next()
    }
  }
  set page(..sheet,header:if work{fronthead}else{none},header-ascent:7mm,footer:if work{context align(center,text(counter(page).display("1"),size:9pt))}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:20pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:4):set text(font:zh-kai,size:12pt,weight:"regular")
  let chapter-num(n)=[#counter(heading).get().first().#n]
  let eq-num(n)=[(#counter(heading).get().first()-#n)]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,weight:"bold",size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:eq-num,number-align:right)
  let numstyle=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric","china-national-standard-gb-t-7714-2025-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numstyle{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  let prev-heading=false
  for x in children{
    if x==none{continue}
    if x.func()==heading{
      if x.at("depth",default:1)==1{
        if not first{next()}
        first=false
        reset()
      }
      if prev-heading{
        show heading:set block(above:0pt)
        x
      }else{x}
      prev-heading=true
    }else{
      x
      if x.func()==text and x.text.match(regex("\\S"))!=none{prev-heading=false}
    }
  }
  let end(t)={
    next()
    align(center,heading(t,numbering:none,outlined:true))
  }
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    let app-num(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let parts=seq(s("appendix"))
    if not parts.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in parts{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if not meta.is_blind and has("publications"){end([作者在读期间科研成果简介]);s("publications")}
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
}
