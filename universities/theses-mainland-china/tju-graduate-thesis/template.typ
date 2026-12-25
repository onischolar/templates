#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let author=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let doctor=g("degree") in ("doctor","professional-doctor","doctor-practice")
  let professional=g("degree") in ("professional-master","master-practice","professional-doctor","doctor-practice")
  let practice=g("degree") in ("master-practice","doctor-practice")
  let degree=if doctor{"博士"}else{"硕士"}
  let genre=if practice{"实践成果总结报告"}else{"学位论文"}
  let label=degree+genre
  let sheet=(paper:"a4",margin:(top:27.5mm,bottom:25.4mm,left:35.7mm,right:27.7mm))
  let next()=pagebreak(weak:true)
  let recto()={
    [#metadata(none)<tju-before-blank>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<tju-after-blank>]
  }
  let blank(p)=query(<tju-before-blank>).any(m=>m.location().page()==p - 1) and query(<tju-after-blank>).any(m=>m.location().page()==p + 1)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let children=seq(slots.body)
  let heads=children.any(x=>x!=none and x.func()==heading)
  let work=children.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let centered(t,size:12pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(t,size:size,font:font,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none and t.caption!=none{
      centered([#t.supplement #numbering(t.numbering,..t.counter.at(t.location()))#h(.5em)#t.caption.body（续）],size:10.5pt)
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:10pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:10pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:zh-serif,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if author==""{()}else{(author,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt)
  let fill(v)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt,x:2pt),align(left,v))
  page(..sheet,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:4pt,row-gutter:5pt,align:left+top,
      [中图分类号],fill(g("clc")),[学校代码],fill(g("school_code")),
      [UDC分类号],fill(g("udc")),[密　　级],fill(g("confidentiality")))
    v(16mm)
    centered("天津大学"+label,size:18pt)
    v(6pt)
    centered(if professional{"（专业学位）"}else{"（学术学位）"},size:14pt)
    v(17mm)
    centered(meta.title,size:22pt,bold:true)
    if g("title_en")!=""{v(7pt);centered(g("title_en"),size:22pt,font:latin-serif,bold:true)}
    v(14mm)
    let fields=((if professional{[专业类别：]}else{[一级学科：]},g("major")),([研究方向（领域）：],g("direction")),([作者姓名：],author),([导师姓名、职称：],if meta.is_blind{""}else{g("supervisor")}))
    let fields=if professional{fields+(([企业导师姓名、职称：],if meta.is_blind{""}else{g("enterprise_supervisor")}),)}else{fields}
    align(center,block(width:100%,grid(columns:(45mm,1fr),column-gutter:3pt,row-gutter:9pt,align:left+top,..fields.map(((k,v))=>(k,fill(v))).flatten())))
    v(13mm)
    if not meta.is_blind and (g("defence_date")!="" or g("committee_chair")!="" or g("committee_members")!=""){
      let person(v)={let a=v.split("|");(a.at(0,default:""),a.at(1,default:""),a.at(2,default:""))}
      let members=g("committee_members").split("\n").filter(x=>x!="")
      table(columns:(27mm,28mm,27mm,1fr),stroke:.5pt,inset:4pt,align:(center,left+top,left+top,left+top),
        [答辩日期],table.cell(colspan:3,align:center,g("defence_date")),
        [答辩委员会],[姓名],[职称],[工作单位],
        [主席],..person(g("committee_chair")),
        ..members.map(x=>([委员],..person(x))).flatten())
    }
    v(1fr)
    if not meta.is_blind{centered(g("department"),size:14pt)}
    v(5pt)
    centered(g("date"),size:14pt)
  })
  if not meta.is_blind and (author!="" or has("declaration") or has("authorization")){
    page(..sheet,header:none,footer:none,numbering:none,{
      centered([独创性声明],size:18pt)
      v(18pt)
      if has("declaration"){s("declaration")}else{
        [本人声明所呈交的#genre#[]是本人在导师指导下进行的研究工作和取得的研究成果，除了文中特别加以标注和致谢之处外，论文/总结报告中不包含其他人已经发表或撰写过的研究成果，也不包含为获得天津大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在文中作了明确说明并表示了谢意。]
      }
      v(26pt)
      align(right,[#genre#[]作者签名：　　　　　　　签字日期：　　　年　　月　　日])
      v(52pt)
      centered(genre+"版权使用授权书",size:18pt)
      v(18pt)
      if has("authorization"){s("authorization")}else{
        [#genre#[]作者完全了解天津大学有关保留、使用#genre#[]的规定。特授权天津大学可以将#genre#[]的全部或部分内容编入有关数据库进行检索，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅或借阅。同意学校向国家有关部门或机构送交#genre#[]的复印件和电子版。]
        [（保密的#genre#[]在解密后适用本授权说明）]
      }
      v(24pt)
      align(left,[作者签名：　　　　　　　　　　　　　导师签名：])
      v(12pt)
      align(left,[签字日期：　　年　月　日　　　　签字日期：　　年　月　日])
    })
  }
  if has("abstract") or has("abstract-en") or heads{
    set page(..sheet,header:none,footer:context centered(numbering("I",counter(page).get().first()),size:9pt),footer-descent:7.9mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      centered([摘　要],size:22pt,bold:true)
      v(20pt)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(20pt)
        block({set par(first-line-indent:0pt);text([关键词：],size:14pt,weight:"bold");meta.keywords_list.join("，")})
      }
      if has("abstract-en") or heads{next()}
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      centered([ABSTRACT],size:22pt,bold:true,font:latin-serif)
      v(20pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        v(20pt)
        block({set par(first-line-indent:0pt);text([KEY WORDS: ],size:14pt,weight:"bold");meta.keywords_en_list.join(", ")})
      }
      if heads{next()}
    }
    if heads{
      centered([目　录],font:zh-sans,size:15pt)
      v(32pt)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:2em)
    }
  }
  if work{recto()}
  let running=context{
    let physical=here().page()
    if blank(physical){return}
    let n=counter(page).get().first()
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=physical).last(default:none)
    let heading-text=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    centered(if calc.odd(physical){heading-text}else{"天津大学"+label},size:10.5pt)
  }
  set page(..sheet,header:if work{running}else{none},header-ascent:12.5mm,footer:if work{context if not blank(here().page()){centered(str(counter(page).get().first()),size:9pt)}}else{none},footer-descent:7.9mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1)}
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[第#n.first()章]}else{numbering("1.1",..n)}})
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:33pt,below:33pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:21pt,below:21pt,sticky:true)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):set block(above:13pt,below:13pt,sticky:true)
  let chapter-num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:n=>[(#chapter-num(n))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
  }
  let first=true
  for x in children{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{recto()}
      first=false
      reset()
    }
    x
  }
  let end(t)={
    recto()
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:8pt)
  }
  if has("appendix"){
    recto()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    let app-image(n)={
      let suffix=if n < 10{"0"+str(n)}else{str(n)}
      numbering("A",calc.max(1,counter(heading).get().first()))+suffix
    }
    show figure.where(kind:image):set figure(numbering:app-image)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let parts=seq(s("appendix"))
    if not parts.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    let first-app=true
    for x in parts{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first-app{recto()}
        first-app=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("publications"){end([发表论文和参加科研情况说明]);s("publications")}
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
}
