#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let phd=g("doctor",d:false)
  let prof=g("professional",d:false)
  let degree=if phd{"博士"}else{"硕士"}
  let document-kind=[哈尔滨医科大学#(degree)学位论文]
  let category=if prof{[专业学位]}else{[学术学位]}
  let people=if blind{()}else{meta.authors.map(a=>a.name)}
  let print=g("print_duplex",d:false)
  let spec=(paper:"a4",margin:(y:38mm,x:32mm))
  let serif=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let view(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let blank()=if print{view([])}
  let new()=pagebreak(weak:true)
  let centerline(c,n:12pt,f:serif,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    text([#c],font:f,size:n,weight:w)
  })
  let row(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),{
    set par(first-line-indent:0pt,justify:false,spacing:0pt);c
  })
  let author=people.join("、")
  let mentors=(private("advisor"),private("advisor_title")).filter(v=>v!="").join("　")
  let faculty=private("faculty")
  let items=(
    ([学科、专业],private("discipline")),([学位类别],category),
    ([#(degree)研究生],author),([指导教师],mentors),([学院名称],faculty),
    ([答辩委员会主席],private("chair")),([答辩委员会委员],private("committee")),
    ([答辩时间],private("defended")),
  )
  let rows(fs,one:42mm)=for (k,val) in fs{
    grid(columns:(one,1fr),column-gutter:8pt,align:bottom,text(k,font:serif),row([#val]));v(5pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  view({
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),[单位代码：10226],[学号：#private("student_id")])
    grid(columns:(1fr,1fr),align:(left,right),[分类号：#g("classification")],[#g("confidentiality")])
    v(22mm);centerline([#(degree)学位论文],n:32pt,f:sans,w:"bold")
    v(13mm);grid(columns:(22mm,1fr),column-gutter:8pt,align:top,
      text([题　目],font:sans,size:16pt,weight:"bold"),row(text(meta.title,font:sans,size:18pt,weight:"bold")))
    v(8mm);block(inset:(x:5mm),rows(items));v(1fr)
    centerline(private("completed"),n:16pt);v(4mm)
  });blank()
  view({
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),[单位代码：10226],[学号：#private("student_id")])
    grid(columns:(1fr,1fr),align:(left,right),[分类号：#g("classification")],[#g("confidentiality")])
    v(12mm);centerline(document-kind,n:20pt,f:sans,w:"bold");v(6mm)
    centerline(meta.title,n:19pt,f:sans,w:"bold")
    if g("title_en")!=""{v(9pt);centerline(g("title_en"),n:15pt,f:latin-serif,w:"bold")}
    v(12mm)
    rows((([论文作者],author),([指导教师],mentors),([申请学位],private("degree_name")),([学位类别],category),([培养单位],faculty),
      ([一级学科],private("first_discipline")),([二级学科],private("discipline")),([研究方向],private("research")),
      ([论文起止时间],private("research_dates")),([答辩委员会主席],private("chair")),([答辩委员会委员],private("committee")),([答辩时间],private("defended"))))
    v(1fr);centerline([哈尔滨医科大学（哈尔滨）],n:15pt);centerline(private("completed"),n:14pt);v(3mm)
  });blank()
  if not blind{
    if g("signed_pdf")!=""{oni-embed-pdf-pages(g("signed_pdf"),pages:(1,))}
    else{view({
      centerline([哈尔滨医科大学研究生学位论文声明],n:16pt,f:sans,w:"bold");v(18pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下进行研究工作所取得的成果，实验数据与结果真实可靠。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的研究成果。对本文研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]
      v(19pt);align(right,[论文作者签名：#h(22mm)#linebreak()日期：年　　月　　日])
      v(26pt);centerline([哈尔滨医科大学研究生学位论文版权使用授权说明],n:15pt,f:sans,w:"bold");v(14pt)
      [本人完全了解学校关于收集、保存和使用学位论文的规定，即：]
      parbreak();[1、按照学校要求提交学位论文的印刷本和电子版本；]
      parbreak();[2、学校有权保存学位论文的印刷本和电子版，可以将本学位论文的全部或部分内容编入有关数据库进行检索，并提供目录检索、借阅及查阅服务；]
      parbreak();[3、学校可以采用影印、缩印、数字化或其它复制手段保存论文；]
      parbreak();[4、学位论文研究成果的责任作者或通讯作者为本人的指导教师，作者署名单位为哈尔滨医科大学；]
      parbreak();[5、保密的论文在解密后遵守此规定。]
      v(15pt);grid(columns:(1fr,1fr),[论文作者签名：],[指导教师签名：])
      v(12pt);align(right,[日期：年　　月　　日])
    })};blank()
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  set heading(numbering:(..q)=>if q.pos().len()==1{numbering("1.",..q.pos())}else{numbering("1.1",..q.pos())})
  show heading:it=>{
    let l=it.level
    let e=it.body==[英文摘要]
    let n=if l==1{15pt}else{12pt}
    set text(font:if e{latin-serif}else if l==1{sans}else{serif},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    if e{[]}
    else if l==1 and it.numbering==none{align(center,block(above:8pt,below:12pt,sticky:true,it))}
    else{block(inset:(left:if l==1{0pt}else if l<=3{24pt}else{36pt}),above:9pt,below:6pt,sticky:true,it)}
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let fol()=context centerline(counter(page).display("1"),n:9pt,f:latin-serif)
  let head=align(right,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt)
    text(document-kind,font:serif,size:9pt)
  })
  set page(..spec,header:none,footer:none,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:15pt,justify:true)
  if body.any(chapter) or "abstract" in slots{
    show outline.entry:it=>link(it.element.location(),block(below:6pt,{
      set text(font:serif,size:12pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#it.page()])
    }))
    sec([目　录],outline(title:none,depth:3,indent:1.4em),list:false)
  }
  if "abbreviations" in slots{
    if print{pagebreak(weak:true,to:"odd")}
    sec([缩略词表],slots.abbreviations,list:false)
  }
  if print{pagebreak(weak:true,to:"odd")}else{new()}
  set page(..spec,header:head,header-ascent:10mm,footer:fol(),footer-descent:7mm,numbering:"1")
  counter(page).update(1)
  let words(t,ks,en:false)=if ks.len()>0{v(12pt);{
    set par(first-line-indent:0pt);[#text(t,weight:"bold",font:if en{latin-serif}else{sans})#ks.join(if en{", "}else{"；"})]
  }}
  if "abstract" in slots{sec([中文摘要],{slots.abstract;words([关键词：],meta.keywords_list)})}
  if "abstract-en" in slots{sec([英文摘要],{
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{centerline(g("title_en"),n:15pt,f:latin-serif,w:"bold");v(10pt)}
    centerline([ABSTRACT],n:15pt,f:latin-serif,w:"bold");v(10pt)
    slots.at("abstract-en");words([Keywords: ],meta.keywords_en_list,en:true)
  })}
  if "preface" in slots{sec([前言],slots.preface)}
  set figure.caption(separator:h(.55em))
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=context if here().page()>f.location().page(){
          block(above:0pt,below:0pt,inset:(bottom:6pt),align(right,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))
        }
        table(columns:t.columns,table.header(table.cell(colspan:n,inset:0pt,more),table.hline(stroke:1.5pt),
          ..h.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  set math.equation(supplement:[公式],number-align:right)
  show math.equation:set par(leading:0pt)
  let phon=counter(footnote)
  let foot-num(n,p)=context{
    let notes=query(footnote).filter(x=>x.location().page()==p)
    let base=if notes.len()>0{phon.at(notes.first().location()).at(0,default:n)}else{n}
    str(calc.max(1,n - base + 1))
  }
  set footnote(numbering:n=>context foot-num(n,here().page()))
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context{
    let l=it.note.location()
    block(breakable:false,[#link(l,foot-num(phon.at(l).first(),l.page()))#h(1em)#it.note.body])
  }
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let by-chapter=g("number_by_chapter",d:false)
  let reset()=if by-chapter{
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let run(parts,app:false,main:false)={
    let k=0
    if main and parts.any(chapter){new();heading([正文],numbering:none)}
    if app and not parts.any(chapter){new();reset();k=1;heading([附录 A],numbering:none)}
    let first=if app{parts.position(chapter)}else{none}
    for (idx,x) in parts.enumerate(){
      if first!=none and idx < first{continue}
      if chapter(x){
        if not main or k>0{new()}
        reset();k+=1
        if app{
          let prefix=if idx==first{parts.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          {let n(v)=if by-chapter{numbering("A.1",k,v)}else{numbering("1",v)};set figure(numbering:n);set math.equation(numbering:v=>[(#n(v))]);prefix.join()}
        }else{x}
      }else{
        let n(v)=if by-chapter{numbering(if app{"A.1"}else{"1.1"},calc.max(k,1),v)}else{numbering("1",v)}
        set figure(numbering:n)
        set math.equation(numbering:v=>[(#n(v))])
        x
      }
    }
  }
  run(body,main:true)
  if "literature-review" in slots{sec([文献综述],slots.at("literature-review"))}
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))
  }
  if "appendix" in slots{run(nodes(slots.appendix),app:true)}
  if not blind and "publications" in slots{sec([学术成果目录],slots.publications)}
  if not blind and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if not blind and "resume" in slots{sec([个人简历],slots.resume)}
  if not blind and g("spine",d:false){
    let vertical(x,width)={
      let symbols=x.clusters()
      let columns=symbols.chunks(width)
      if columns.len()>0{
        align(center,grid(columns:(auto,)*columns.len(),column-gutter:2pt,
          ..columns.map(seq=>stack(dir:ttb,spacing:1.5pt,..seq.map(c=>text(c,font:serif,size:10.5pt))))))
      }
    }
    view({set par(spacing:0pt);vertical(meta.title,16);v(1fr);vertical(author,9);v(1fr)
      vertical("哈尔滨医科大学"+degree+"学位论文",16)})
  }
}
