#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let anon=meta.is_blind
  let names=if anon{()}else{meta.authors.map(a=>a.name)}
  let author=names.join("、")
  let title=meta.title
  let en=g("title_en")
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let pg=(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm))
  let n()=pagebreak(weak:true)
  let q(c,size,font:serif,weight:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text(c,size:size,font:font,weight:weight,top-edge:1em,bottom-edge:0pt)
  }))
  let leaf(x)=page(..pg,header:none,footer:none,numbering:none,x)
  // The source cover uses paired underlined values. Preserve the pairs for
  // ordinary values, but allow an unusually long real value the whole row.
  let field(rows,cover:false)=context{
    let c1=if cover{32mm}else{36mm}
    let c2=if cover{32mm}else{26mm}
    let avail=(155mm - c1 - c2 - 15pt)/2
    let val(x)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),align(left,x))
    let cells=rows.map(r=>{
      let (k1,v1,k2,v2)=r
      if measure(v1,width:avail).height>2.55*text.size or measure(v2,width:avail).height>2.55*text.size{
        (k1,grid.cell(colspan:3,val(v1)),k2,grid.cell(colspan:3,val(v2)))
      }else{(k1,val(v1),k2,val(v2))}
    }).flatten()
    grid(columns:(c1,1fr,c2,1fr),column-gutter:5pt,row-gutter:if cover{10pt}else{7pt},align:left+top,..cells)
  }
  show:oni-academic-defaults
  set document(title:title,author:names)
  set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let names-block()={
    q([中国计量大学],36pt)
    v(15pt)
    q([本科毕业设计（论文）],24pt,font:sans,weight:"bold")
  }
  let title-block()={
    q(title,24pt,weight:"bold")
    if g("subtitle")!=""{v(4pt);q(g("subtitle"),18pt)}
    if en!=""{v(8pt);q(en,24pt,font:latin-serif,weight:"bold")}
    if g("subtitle_en")!=""{v(4pt);q(g("subtitle_en"),18pt,font:latin-serif)}
  }
  let advisor=([#g("advisor") #g("advisor_rank")])
  let degree=g("degree")
  let deg=if degree!=""{degree+"学士"}else{""}
  leaf({
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    v(30pt);names-block();v(.8fr);title-block();v(.95fr)
    set text(size:18pt)
    field((
      ([学生姓名],author,[学号],g("student_id")),
      ([学生专业],g("major"),[班级],g("class_group")),
      ([二级学院],g("department"),[指导教师],advisor),
    ),cover:true)
    v(.8fr);q([中国计量大学],18pt);v(9pt);q(g("date"),18pt);v(6pt)
  })
  if not anon and g("signed_declaration")!=""{oni-embed-pdf-pages(g("signed_declaration"),pages:(1,))}
  else{leaf({
    v(78pt);q([郑重声明],22pt,font:sans,weight:"bold");v(22pt)
    set text(size:16pt,top-edge:16pt,bottom-edge:0pt)
    set par(leading:7pt,spacing:5pt)
    [本人呈交的毕业设计论文，是在导师的指导下，独立进行研究工作所取得的成果，所有数据、图片资料真实可靠。尽我所知，除文中已经注明引用的内容外，本学位论文的研究成果不包含他人享有著作权的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确的方式标明。本学位论文的知识产权归属于培养单位。]
    v(44pt)
    block({set par(first-line-indent:0pt);[学生签名：#box(width:85pt,line(length:100%,stroke:.45pt))#h(1.5em)日期：#g("declaration_date")]})
  })}
  leaf({
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    field((
      ([分类号：],g("clc"),[密级：],g("secrecy")),
      ([UDC：],g("udc"),[学校代码：],[10356]),
    ))
    v(42pt);names-block();v(.7fr);title-block();v(.77fr)
    set text(size:14pt)
    field((
      ([作　者],author,[学号],g("student_id")),
      ([申请学位],deg,[指导教师],advisor),
      ([学科专业],g("major"),[培养单位],[中国计量大学]),
      ([答辩委员会主席],g("chair"),[评阅人],g("reviewer")),
    ))
    v(.63fr);q(g("date"),14pt);v(12pt)
  })
  if has("acknowledgements") and not anon{
    leaf({
      q([致　谢],15pt,font:sans,weight:"bold");v(14pt);slots.acknowledgements
    })
  }
  let folio(loc)={
    let p=loc.page()
    let b=query(<cjlu-main>).at(0,default:none)
    let s=query(<cjlu-front>).at(0,default:none)
    let e=query(<cjlu-front-end>).at(0,default:none)
    if b!=none and p>=b.location().page(){numbering("1",p - b.location().page() + 1)}
    else if s!=none and p>=s.location().page() and (e==none or p <= e.location().page()){numbering("I",p - s.location().page() + 1)}
    else{""}
  }
  set page(..pg,header:none,numbering:none,footer:context{
    let x=folio(here());if x!=""{q(x,9pt)}
  })
  [#metadata(none)<cjlu-front>]
  let nums(..ns)={
    let a=ns.pos();let i=a.last();let k=a.len()
    if k==4{[（#i）]}
    else if k>=5{numbering("①",i)}
    else{numbering("1.1",..a)}
  }
  let apps(..ns)={let a=ns.pos();if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}}
  set heading(numbering:nums)
  show heading:it=>{
    let j=it.level
    block(width:100%,sticky:true,above:if j==1{7pt}else{5pt},below:if j==1{13pt}else{3pt},{
      [#metadata(it.location())<cjlu-target>]
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      text(it,font:sans,weight:"bold",size:(15pt,14pt,12pt,12pt,12pt).at(j - 1,default:12pt))
    })
  }
  show outline.entry:it=>context {
    let t=it.element.location()
    let v=query(<cjlu-target>).find(x=>x.value==t)
    let l=if v==none{t}else{v.location()}
    let prefix=it.prefix()
    set text(font:serif,size:12pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    link(l,block(width:100%,inset:(left:(it.level - 1)*1em),[
      #if prefix!=none{[#prefix#h(.65em)]}#it.body()#h(.2em)#box(width:1fr,repeat[.])#h(.3em)#folio(l)
    ]))
  }
  let special(h,shown,n:15pt,f:sans)={
    show heading:x=>block(width:100%,sticky:true,{
      [#metadata(x.location())<cjlu-target>]
      q(shown,n,font:f,weight:"bold")
    })
    heading(h,numbering:none)
  }
  let abst(c,keys,eng:false)={
    let f=if eng{latin-serif}else{serif}
    special(if eng{[Abstract]}else{[摘要]},if eng{en}else{title},
      n:if eng{14pt}else{12pt},f:if eng{latin-serif}else{sans})
    v(14pt)
    set text(font:f,size:12pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    text(weight:"bold",if eng{[Abstract: ]}else{[摘要：]})
    c
    if keys.len()>0{
      v(6pt)
      par(text(weight:"bold",if eng{[Keywords: ]}else{[关键词：]})+keys.join(if eng{"; "}else{"；"}))
    }
    par(text(weight:"bold",if eng{[Classification: ]}else{[中图分类号：]})+g("clc"))
    n()
  }
  if has("abstract"){abst(slots.abstract,meta.keywords_list)}
  if has("abstract-en"){abst(slots.at("abstract-en"),meta.keywords_en_list,eng:true)}
  special([目次],[目　次]);v(8pt)
  outline(title:none,depth:3)
  [#metadata(none)<cjlu-front-end>]
  pagebreak(weak:true,to:"odd")
  set page(..pg,numbering:none,header:context{
    let end=query(<cjlu-data>).at(0,default:none)
    if end==none or here().page() < end.location().page(){
      q([中国计量大学本科毕业设计（论文）],9pt)
    }
  },footer:context{
    let p=folio(here());if p!=""{q(p,9pt)}
  })
  [#metadata(none)<cjlu-main>]
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):a=>{
    show table:t=>{
      let z=t.children.at(0,default:none)
      if z!=none and z.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let k=z.children.len()
        let repeat=table.cell(colspan:k,inset:(top:2pt,bottom:4pt),context if here().page()>a.location().page() and a.numbering!=none{
          q([表 #numbering(a.numbering,..counter(figure.where(kind:table)).at(a.location())) #a.caption.body（续）],9pt)
        })
        table(columns:(1fr,)*k,
          table.header(repeat,table.hline(stroke:1pt),..z.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    a
  }
  set table(stroke:none,align:center+horizon,inset:4pt)
  show table:set text(font:serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):it=>context{
    if it.numbering==none{it}else{
      let tag=numbering(it.numbering,..counter(math.equation).at(it.location()))
      let eq=math.equation(it.body,block:false)
      if measure(eq).width>117mm{it}else{
        block(width:100%,inset:(left:2em),above:7pt,below:7pt,
          grid(columns:(auto,1fr,auto),align:left+horizon,column-gutter:4pt,
            eq,box(width:100%,repeat[…]),tag))
      }
    }
  }

  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let chaptered(xs,app:false)={
    let j=0
    let items=parts(xs)
    let k=if app{items.position(is-chapter)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}

    for x in (if k!=none{items.slice(k)}else{items}){
      if is-chapter(x){
        if j>0{n()}
        j+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
        if app and j==1{for q in prefix{set figure(numbering:i=>numbering("A.1",1,i));set math.equation(numbering:i=>[(#numbering("A.1",1,i))]);q}}
      }else{
        let k=calc.max(1,j)
        let f=if app{"A.1"}else{"1.1"}
        set figure(numbering:i=>numbering(f,k,i))
        set math.equation(numbering:i=>[(#numbering(f,k,i))])
        x
      }
    }
  }
  chaptered(slots.body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    n();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:3pt)
  }
  if has("appendix"){
    n();counter(heading).update(0)
    set heading(numbering:apps)
    if not parts(slots.appendix).any(is-chapter){heading([附录],numbering:apps)}
    chaptered(slots.appendix,app:true)
  }
  n()
  [#metadata(none)<cjlu-data>]
  special([学位论文数据集],[学位论文数据集]);v(10pt)
  let fmt=("文本","图像","视频","音频","多媒体","其他").map(x=>[#x（#if x==g("data_format"){[√]}）]).join(h(.35em))
  let tr(cols)=cols.map(((c,v,k))=>table.cell(colspan:k,block({set par(first-line-indent:0pt,leading:3pt,spacing:0pt);[ #c #linebreak() #v ]})))
  let r(k,v,c:3)=(k,v,c)
  let tabledata=(
    (r([关键词∗],meta.keywords_list.join("；"),c:6),r([密级∗],g("secrecy"),c:2),r([中图分类号∗],g("clc"),c:2),r([UDC],g("udc"),c:2)),
    (r([论文赞助],g("support"),c:12),),
    (r([学位授予单位∗],[中国计量大学]),r([学位授予单位代码∗],[10356]),r([学位类别∗],degree),r([学位级别∗],[学士])),
    (r([论文题名∗],title,c:9),r([论文语种∗],g("language"))),
    (r([并列题名∗],en,c:12),),
    (r([作者姓名∗],author,c:6),r([学号∗],g("student_id"),c:6)),
    (r([培养单位名称∗],[中国计量大学]),r([培养单位代码∗],[10356]),r([培养单位地址],[浙江省杭州下沙高教园区学源街]),r([邮编],[310018])),
    (r([学科专业∗],g("major")),r([研究方向∗],g("direction")),r([学制∗],g("duration")),r([学位授予年∗],g("award_year"))),
    (r([论文提交日期∗],g("date"),c:12),),
    (r([导师姓名∗],g("advisor"),c:6),r([职称∗],g("advisor_rank"),c:6)),
    (r([评阅人],g("reviewer"),c:6),r([答辩委员会主席∗],g("chair"),c:6)),
    (r([答辩委员会成员],g("committee"),c:12),),
    (r([电子版论文提交格式],[#fmt#linebreak()推荐格式：application/msword；application/pdf],c:12),),
    (r([电子版论文出版（发布者）],g("publisher"),c:4),r([电子版论文出版（发布）地],g("publication_place"),c:4),r([权限声明],g("rights"),c:4)),
  )
  let rows=tabledata.map(tr).flatten()
  table(columns:(1fr,)*12,stroke:.35pt,inset:3.5pt,align:left,
    ..rows,table.cell(colspan:12,context [论文总页数∗：#counter(page).final().first()]))
}
