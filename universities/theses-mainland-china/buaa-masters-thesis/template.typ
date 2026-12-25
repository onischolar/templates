#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let body=slots.body
  let children=body.at("children",default:(body,)).filter(x=>x!=none)
  let has-headings=children.any(x=>x.func()==heading)
  let work=children.any(x=>x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none))
  let professional=g("degree")=="professional-master"
  let humanities=g("heading_style")=="humanities"
  let duplex=g("duplex")==true
  let degree=if professional{"专业硕士学位论文"}else{"硕士学位论文"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let names=if candidate==""{()}else{(candidate,)}
  let sheet=(paper:"a4",margin:25mm)
  let number=if meta.is_blind or g("student_id")==""{""}else{"10006"+g("student_id")}
  let next()=pagebreak(weak:true)
  let recto()={
    if duplex{
      [#metadata(none)<buaa-before>]
      pagebreak(to:"odd",weak:true)
      [#metadata(none)<buaa-after>]
    }else{next()}
  }
  let blank(p)=duplex and query(<buaa-before>).any(e=>e.location().page()==p - 1) and query(<buaa-after>).any(e=>e.location().page()==p + 1)
  let c(body,size:16pt,font:zh-sans,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:0.25em,spacing:0pt)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let labels(data,width:36mm)=grid(columns:(width,1fr),column-gutter:2mm,row-gutter:5pt,align:(left+top,left+top),..data.map(((k,v))=>(k,v)).flatten())
  let top-data()={
    set par(leading:5.25pt,spacing:0pt)
    set text(font:latin-serif.slice(0,3)+zh-sans,size:10.5pt,weight:"bold")
    labels((([中图分类号：],g("clc")),([论 文 编 号：],number)),width:30mm)
    if g("classification")!=""{parbreak();[密级：#g("classification")]}
  }
  let notes(n)=context{
    let all-notes=query(footnote)
    let anchor=all-notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let anchor-page=if anchor==none{here().page()}else{anchor.location().page()}
    let page-notes=all-notes.filter(f=>f.location().page()==anchor-page)
    let pos=page-notes.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if pos==none{n}else{pos+1})
  }
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none and f.caption!=none{
      c([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))#h(.5em)#f.caption.body（续）],size:10.5pt,font:zh-serif,bold:true)
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.above{
      p.words
      block(sticky:true,above:12pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:12pt,p.captions)
    }
    if p.note!=none{block(above:6pt,below:12pt,align(left,text(p.note,size:9pt,font:zh-serif)))}
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  set footnote(numbering:notes)
  set footnote.entry(indent:0pt,gap:.5em)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:0pt,hanging-indent:1.5em)
  page(..sheet,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false)
    top-data()
    v(32mm)
    align(center,image("assets/wordmark.png",width:75.7mm,alt:"北京航空航天大学"))
    v(4mm)
    c(degree,size:48pt,font:zh-kai,bold:true)
    v(27mm)
    c(meta.title,size:32pt,font:zh-serif,bold:true)
    if g("subtitle")!=""{c([——#g("subtitle")],size:32pt,font:zh-serif,bold:true)}
    v(1fr)
    if not meta.is_blind and (candidate!="" or g("major")!="" or g("supervisor")!="" or g("department")!=""){
      set text(font:latin-serif.slice(0,3)+zh-sans,size:14pt)
      align(center,block(width:104mm,labels((([作者姓名],candidate),(if professional{[专业名称]}else{[学科专业]},g("major")),([指导教师],g("supervisor")),([培养学院],g("department")))+if g("special_plan")!=""{(([专项计划],g("special_plan")),)}else{()},width:32mm)))
    }
    v(14mm)
  })
  if candidate!="" or work or g("title_en")!=""{
    page(paper:"a4",margin:(top:65mm,bottom:30mm,x:25mm),header:none,footer:none,numbering:none,{
      set text(font:latin-serif,size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:4pt)
      c(g("title_en"),size:18pt,font:latin-serif,bold:true)
      v(57pt)
      if g("degree_name_en")!=""{
        c(if professional{[A Dissertation Submitted for the Professional Degree of#linebreak()#g("degree_name_en")]}else{[A Dissertation Submitted for the Degree of #g("degree_name_en")#if g("major_en")!=""{linebreak();[in #g("major_en")]}]},size:14pt,font:latin-serif)
      }
      v(114pt)
      if not meta.is_blind{
        pad(left:40mm,{
          set text(size:15pt,weight:"bold")
          [Candidate: #if g("author_en")!=""{g("author_en")}else{candidate}]
          v(15pt)
          [Supervisor: #g("supervisor_en")]
        })
      }
      v(1fr)
      c(g("department_en"),size:15pt,font:latin-serif)
      c([Beihang University, Beijing, China],size:15pt,font:latin-serif)
      v(10mm)
    })
    page(..sheet,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false)
      top-data()
      v(24mm)
      c([硕　士　学　位　论　文],size:18pt)
      v(12mm)
      c(meta.title,size:24pt,bold:true)
      if g("subtitle")!=""{c(g("subtitle"),size:24pt,bold:true)}
      v(1fr)
      if not meta.is_blind{
        set text(font:zh-serif,size:12pt)
        set par(leading:12pt,spacing:12pt)
        let pair(a,b,c,d)=(a,b,c,d)
        let data=(
          pair([作者姓名],candidate,[申请学位级别],g("degree_name")),
          pair([指导教师姓名],g("supervisor"),[职称],g("supervisor_rank")),
          pair(if professional{[专业名称]}else{[学科专业]},g("major"),[研究方向],g("research")),
        )+(if professional{()}else{(pair([一级学科],g("primary_discipline"),[学科方向],g("track")),)})+(
          pair([学习时间自],g("study_from"),[至],g("study_to")),
          pair([论文提交日期],g("submission_date"),[论文答辩日期],g("defence_date")),
          pair([学位授予单位],[北京航空航天大学],[学位授予日期],g("degree_date"))
        )
        grid(columns:(32mm,47mm,32mm,1fr),column-gutter:1.5mm,row-gutter:8pt,align:(left+top,left+top,left+top,left+top),..data.flatten())
      }
      v(20mm)
    })
  }
  if not meta.is_blind and (candidate!="" or has("declaration") or has("authorization")){
    page(..sheet,header:none,footer:none,numbering:none,{
      c([关于学位论文的独创性声明],size:16pt)
      v(15.75pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：所呈交的论文是本人在指导教师指导下独立进行研究工作所取得的成果，论文中有关资料和数据是实事求是的。尽我所知，除文中已经加以标注和致谢外，本论文不包含其他人已经发表或撰写的研究成果，也不包含本人或他人为获得北京航空航天大学或其它教育机构的学位或学历证书而使用过的材料。与我一同工作的同志对研究所做的任何贡献均已在论文中作出了明确的说明。]
        parbreak()
        [若有不实之处，本人愿意承担相关法律责任。]
        v(12pt)
        align(right,[学位论文作者签名：　　　　　　日期：　　年　月　日])
      }
      v(32pt)
      c([学位论文使用授权书],size:16pt)
      v(15.75pt)
      if has("authorization"){s("authorization")}else{
        [本人完全同意北京航空航天大学有权使用本学位论文（包括但不限于其印刷版和电子版），使用方式包括但不限于：保留学位论文，按规定向国家有关部门（机构）送交学位论文，以学术交流为目的赠送和交换学位论文，允许学位论文被查阅、借阅和复印，将学位论文的全部或部分内容编入有关数据库进行检索，采用影印、缩印或其他复制手段保存学位论文。]
        parbreak()
        [保密学位论文在解密后的使用授权同上。]
        v(12pt)
        align(right,[学位论文作者签名：　　　　　　日期：　　年　月　日])
        align(right,[指导教师签名：　　　　　　　日期：　　年　月　日])
      }
    })
  }
  let folio(fmt)=context{
    if not blank(here().page()){align(center,text(counter(page).display(fmt),font:latin-serif,size:10.5pt))}
  }
  let front-head(t,size:16pt,font:zh-sans)={
    c(t,size:size,font:font,bold:true)
    v(15.75pt)
  }
  if has("abstract") or has("abstract-en") or work{
    set page(..sheet,header:none,footer:folio("I"),footer-descent:10mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      front-head([摘　　要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();set text(font:zh-sans);[#strong[关键词：]#meta.keywords_list.join("，")]}
      if has("abstract-en") or work{recto()}
    }
    if has("abstract-en"){
      front-head([Abstract],font:latin-serif)
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join(", ")]}
      if work{recto()}
    }
    if has-headings{
      front-head([目　　录],size:18pt)
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      show outline.entry.where(level:1):set text(font:latin-serif.slice(0,3)+zh-sans,size:12pt)
      show outline.entry.where(level:2):set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:3):set text(font:zh-serif,size:10.5pt)
      outline(title:none,depth:3,indent:12pt)
      if g("lists")==true{context{
        let figs=query(figure.where(kind:image))
        let tabs=query(figure.where(kind:table))
        if figs.len()+tabs.len()>0{
          recto()
          if g("separate_lists")==true{
            if figs.len()>0{
              front-head([插图清单])
              outline(title:none,target:figure.where(kind:image),indent:0pt)
            }
            if tabs.len()>0{
              if figs.len()>0{recto()}
              front-head([附表清单])
              outline(title:none,target:figure.where(kind:table),indent:0pt)
            }
          }else{
            front-head(if figs.len()==0{[附表清单]}else if tabs.len()==0{[插图清单]}else{[插图和附表清单]})
            if figs.len()>0{outline(title:none,target:figure.where(kind:image),indent:0pt)}
            if tabs.len()>0{outline(title:none,target:figure.where(kind:table),indent:0pt)}
          }
        }
      }}
      if has("symbols"){recto();front-head([主要符号表]);s("symbols")}
      if has("abbreviations"){recto();front-head([缩略语说明]);s("abbreviations")}
      recto()
    }
  }
  let sec-num(..ns)={
    let n=ns.pos()
    if humanities{
      let j=n.last()
      if n.len()==1{numbering("一、",j)}else if n.len()==2{numbering("（一）",j)}else if n.len()==3{numbering("1、",j)}else{numbering("（1）",j)}
    }else if n.len()==1{[第#numbering("一",n.first())章　]}else{numbering("1.1",..n)}
  }
  let running=context{
    let p=here().page()
    if blank(p){return}
    let heads=query(heading.where(level:1)).filter(e=>e.location().page()<=p)
    let head=heads.last(default:none)
    if head!=none and query(<buaa-body-start>).len()>0{
      let t=if head.numbering==none{head.body}else{[#numbering(head.numbering,..counter(heading).at(head.location()))#head.body]}
      let name=if (head.numbering==none and head.body!=[结论]) or query(<buaa-appendix-start>).any(e=>e.location().page()<=p){t}else if calc.odd(p - query(<buaa-body-start>).first().location().page() + 1){[北京航空航天大学硕士学位论文]}else{t}
      block(width:100%,{
        align(center,text(name,font:zh-serif,size:9pt))
        v(1pt)
        line(length:100%,stroke:.5pt)
      })
    }
  }
  set page(..sheet,header:running,header-ascent:10mm,footer:folio("1"),footer-descent:10mm,numbering:"1")
  counter(page).update(1)
  if work{[#metadata(none)<buaa-body-start>]}
  set heading(numbering:sec-num)
  show heading:set text(font:latin-serif.slice(0,3)+zh-sans,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show heading:set block(above:.5em,below:.5em,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  let chapter-num(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)},inset:(x:4pt,y:3pt),align:center+horizon)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:n=>[(#chapter-num(n))],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>super(x)
    it
  }
  let section-start()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  let unnumbered=false
  for x in children{
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{next()}
      first=false
      unnumbered=x.body==[结论]
      section-start()
    }
    if unnumbered and x.func()==heading{
      set heading(numbering:none)
      x
    }else{x}
  }
  let end(t)={recto();heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:3pt)
  }
  if has("appendix"){
    recto()
    [#metadata(none)<buaa-appendix-start>]
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录#numbering("A",n.first())　]}else{numbering("A.1",..n)}
    })
    let app-num(n)=numbering("A.1",counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
    let first-app=true
    for x in s("appendix").at("children",default:(s("appendix"),)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first-app{recto()}
        first-app=false
        section-start()
      }
      x
    }
  }
  if not meta.is_blind and has("publications"){end([攻读硕士学位期间取得的研究成果]);s("publications")}
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
}
