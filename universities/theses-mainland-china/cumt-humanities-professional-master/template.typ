#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let named(k)=if blind{"*"}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let school="中国矿业大学"
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let fs=zh-fangsong
  let sheet=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第#cn(xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,m:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let back()=if not single{leaf(box(width:0pt,height:0pt))}
  let under(c,f:fs,n:14pt)=block(width:100%,inset:(bottom:4pt,top:2pt),stroke:(bottom:.4pt),{
    cen(if c==""{box(width:1pt,height:1em)}else{c},n:n,font:f)
  })
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let new()=pagebreak(weak:true)
  let section(t,c,listed:true,toc-key:none)={
    new();let h=heading(t,numbering:none,outlined:listed)
    if toc-key==none{h}else{[#h#label("cumt-fixed-" + toc-key)]}
    c
  }
  let folio-form(loc)={
    let z=query(<cumt-mba-body>).at(0,default:none)
    if z!=none and loc.page()>=z.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(folio-form(here())),n:9pt,font:latin-serif,w:"bold")
  let degree=if g("degree")==""{"工商管理硕士"}else{g("degree")}
  let heading-text(h)=if h.numbering==none{split-caption(h.body).first()}else{
    [#numbering(h.numbering,..counter(heading).at(h.location())) #split-caption(h.body).first()]
  }
  let header=context {
    let stop=query(<cumt-main-end>).at(0,default:none)
    if stop==none or here().page() < stop.location().page(){
      let hs=query(heading.where(level:1))
      let h=hs.find(x=>x.location().page()==here().page())
      let h=if h==none{hs.filter(x=>x.location().page() < here().page()).at(-1,default:none)}else{h}
      if calc.odd(here().page()){
        if h!=none{cen(heading-text(h),n:9pt)}
      }else{cen(degree+"专业学位论文",n:9pt)}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let titles()={
    cen(meta.title,n:22pt,font:sans,w:"bold")
    if g("title_en")!=""{v(8pt);cen(g("title_en"),n:22pt,font:latin-serif)}
  }
  leaf({
    if not blind{align(left,image("cumt-cover-emblem.jpg",width:38mm))}
    v(15pt);cen([#degree 专业学位论文],n:18pt)
    v(1.3fr);titles();v(1.3fr)
    cen([作　者：#(if blind{"*"}else{ns.join("、")})],n:15pt)
    v(12pt);cen([导　师：#named("advisor") #(if not blind{g("advisor_title")})],n:15pt)
    v(1.5fr)
    cen(if blind{"*"}else{school},n:18pt,font:zh-kai)
    v(12pt);cen(if blind{"*"}else{g("date")},n:18pt,font:zh-kai)
  })
  if not blind{
    if g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
    else{leaf({
      cen([学位论文使用授权声明],n:18pt,font:sans,w:"bold");v(18pt)
      set text(font:zh-kai)
      [本人完全了解中国矿业大学有关保留、使用学位论文的规定，同意本人所撰写的学位论文的使用授权按照学校的管理规定处理：]
      par([作为申请学位的条件之一，学位论文著作权拥有者须授权所在学校拥有学位论文的部分使用权，即：①学校档案馆和图书馆有权保留学位论文的纸质版和电子版，可以使用影印、缩印或扫描等复制手段保存和汇编学位论文；②为教学和科研目的，学校档案馆和图书馆可以将公开的学位论文作为资料在档案馆、图书馆等场所或在校园网上供校内师生阅读、浏览；③同意学校向主管部门或学校指定的相关机构送交学位论文的印刷版和电子版。])
      par([（保密的学位论文在解密后适用本授权声明）。])
      v(24pt);[作者签名：　　　　　　　　　　　导师签名：];par([年　月　日　　　　　　　　　　　年　月　日])
    })}
    leaf({
      grid(columns:(1fr,1fr),gutter:8pt,[中图分类号　#g("class_code")],[学校代码　10290],[UDC　#g("udc")],[密　级　#g("classification")])
      v(32pt);cen(school,n:26pt,font:zh-kai)
      v(12pt);cen([#degree 专业学位论文],n:26pt,font:face,w:"bold")
      v(1fr);titles();v(1fr)
      let fields=(("作　者",ns.join("、")),("导　师",g("advisor")),("申请学位",g("degree_awarded")),
        ("培养单位",g("unit")),("学科专业",g("major")),("研究方向",g("research")),("答辩委员会主席",g("chair")),("评阅人",g("reviewer")))
      grid(columns:(20mm,1fr,20mm,1fr),column-gutter:4pt,row-gutter:10pt,align:left+horizon,
        ..fields.map(((a,b))=>(text(a,font:sans,size:14pt),under(b,f:face))).flatten())
      v(1fr);cen(g("inner_date"),n:14pt)
    })
    if "acknowledgements" in slots{leaf({
      cen([致谢],n:18pt,font:sans,w:"bold");v(12pt);set text(font:zh-kai);slots.acknowledgements
    })}
  }
  set heading(numbering:"1.1.1")
  show heading: it=>{
    if it.level>2{block(above:6pt,below:6pt,sticky:true,text(it,font:sans,size:14pt))}
    else{
      let (zh,en)=split-caption(it.body)
      if en==none{
        align(left,block(above:6pt,below:if it.level==1{0pt}else{6pt},sticky:true,
          text(it,font:sans,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})))
      }else{
        let v0=it.numbering
        let tag=context if v0!=none{numbering(v0,..counter(heading).at(it.location()))}
        align(left,block(above:6pt,below:if it.level==1{0pt}else{6pt},sticky:true,{
          set par(first-line-indent:0pt,justify:false,leading:if it.level==1{0pt}else{5pt})
          text([#tag #zh],font:sans,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})
          linebreak()
          text([#tag #en],font:latin-serif,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})
        }))
      }
    }
  }
  let body=nodes(slots.body)
  let kw(t,x,sep)=if x.len()>0{v(10pt);strong(t);x.join(sep)}
  let listing(en:false)={
    show outline.entry:it=>{
      let (cn,translated)=split-caption(it.element.body)
      let key=it.element.at("label",default:none)
      let text-en=((<cumt-fixed-refs>,[References]),(<cumt-fixed-bio>,[Author’s Resume]),(<cumt-fixed-decl>,[Declaration of Thesis/Dissertation Originality]),(<cumt-fixed-data>,[Thesis/Dissertation Data Collection])).find(v=>v.first()==key)
      if (en and key not in (<cumt-fixed-zh-abs>,<cumt-fixed-zh-toc>,<cumt-fixed-lof>,<cumt-fixed-lot>,<cumt-fixed-vars>)) or (not en and key not in (<cumt-fixed-en-abs>,<cumt-fixed-en-toc>)){
        let heading-label=if en and translated!=none{translated}else if en and text-en!=none{text-en.last()}else{cn}
        link(it.element.location(),it.indented(it.prefix(),[
          #text(heading-label,font:if en{latin-serif}else{face},weight:if it.level==1{"bold"}else{"regular"})
          #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(folio-form(it.element.location()),..counter(page).at(it.element.location()))
        ]))
      }
    }
    outline(title:none,depth:2,indent:2em)
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set page(..sheet,header:none,footer:folio,footer-descent:7.7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　要],toc-key:"zh-abs",{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{section([Abstract],toc-key:"en-abs",{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})}
  if body.any(root){
    section([目　录],toc-key:"zh-toc",listing(),listed:true)
    section([Contents],toc-key:"en-toc",listing(en:true),listed:true)
    section([图清单],toc-key:"lof",outline(title:none,target:figure.where(kind:image)))
    section([表清单],toc-key:"lot",outline(title:none,target:figure.where(kind:table)))
  }
  if "symbols" in slots{section([变量注释表],toc-key:"vars",slots.symbols)}
  pagebreak(weak:true,to:"odd");set page(header:header,header-ascent:10.4mm)
  counter(page).update(1);[#metadata(none)<cumt-mba-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #split-caption(f.caption.body).first()（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #str(n)#linebreak()#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f="1-1"
        set heading(numbering:if appendix{(..xs)=>numbering("1.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  new();[#metadata(none)<cumt-main-end>]
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],toc-key:"refs",render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{series((heading([]),)+xs,appendix:true)}
    else{
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      series((xs.at(first),)+prefix+xs.slice(first+1),appendix:true)
    }
  }
  if blind or "biography" in slots or "publications" in slots{
    section([作者简介],toc-key:"bio",if blind{"*"}else{[#slots.at("biography",default:[])#slots.at("publications",default:[])]})
  }
  if not blind{
    if g("originality_pdf")!=""{
      new()
      let signed=g("originality_pdf")
      place(top+left,dx:-31.7mm,dy:-25.4mm,image("/"+signed,page:1,width:210mm,height:297mm,fit:"contain"))
      v(1pt)
    }else{
      show heading: it=>align(center,block(above:6pt,below:0pt,sticky:true,text(it,font:sans,weight:"bold",size:22pt)))
      section([学位论文原创性声明],toc-key:"decl",slots.at("declaration",default:[本人郑重声明：所呈交的学位论文《#meta.title》，是本人在导师指导下，在中国矿业大学攻读学位期间进行的研究工作所取得的成果。据我所知，除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。#v(32pt)#align(right,[学位论文作者签名：　　　　　　　　　])#v(14pt)#align(right,[年　　　月　　　日])] ))
    }
    section([学位论文数据集],toc-key:"data",if "dataset" in slots{slots.dataset}else{
      let rows=(
        ("关键词*",meta.keywords_list.join("；")),("密级*",g("classification")),("中图分类号*",g("class_code")),("UDC",g("udc")),("论文资助",g("funding")),
        ("学位授予单位名称*","中国矿业大学"),("学位授予单位代码*","10290"),("学位类别*",degree),("学位级别*","硕士"),
        ("论文题名*",meta.title),("并列题名",g("title_en")),("论文语种*",meta.lang_code),("作者姓名*",ns.join("、")),("学号*",g("student_id")),
        ("培养单位名称*",g("unit")),("培养单位代码*",g("unit_code")),("培养单位地址",g("unit_address")),("邮编",g("unit_postcode")),
        ("学科专业*",g("major")),("研究方向*",g("research")),("学制*",g("duration")),("学位授予年*",g("award_year")),("论文提交日期*",g("submitted")),
        ("导师姓名*",g("advisor")),("职称*",g("advisor_title")),("评阅人",g("reviewer")),("答辩委员会主席*",g("chair")),("答辩委员会成员",g("committee_members")),
        ("电子版论文提交格式","application/pdf"),("电子版论文出版（发布）者",g("publisher")),("电子版论文出版（发布）地",g("publisher_place")),
        ("权限声明",g("rights")),("论文总页数*",context {let l=query(<cumt-final-page>).at(0,default:none);if l!=none{l.location().page()}}))
      grid(columns:(58mm,1fr),stroke:.45pt,inset:3pt,align:left+horizon,
        ..rows.map(((a,b))=>(text(a,size:10.5pt),text([#b],size:10.5pt))).flatten())
    })
    [#metadata(none)<cumt-final-page>]
  }
}
