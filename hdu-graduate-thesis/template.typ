#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..a)={
    let x=a.pos()
    if x.len()<=4{numbering("1.1",..x)}
    else if x.len()==5{[(#x.last())]}
    else{[#x.last())]}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let fmt(loc)={
    let start=query(<hdu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(fmt(here())),n:10.5pt)
  let phd=g("doctoral")==true
  let degree=if phd{"博士"}else{"硕士"}
  let degree-en=if phd{"Doctor"}else{"Master"}
  let pro=g("professional")==true
  let detailed=g("detailed_abstract")==true
  let discipline=if pro{g("profession")}else{g("major")}
  let title-cn=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  let header=if not anonymous{cen("杭州电子科技大学"+degree+"学位论文",n:10.5pt)}else{none}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let row(k,v,f:face,n:14pt)=(text(k,font:f,size:n),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),cen(v,n:n,font:f)))
  if anonymous{
    page(paper:"a4",margin:(top:25mm,bottom:25mm,left:27mm,right:27mm),header:none,footer:none,numbering:none,{
      v(34mm);cen("浙 江 省 "+degree.at(0)+" 士 学 位 论 文",n:30pt,w:"bold")
      v(24mm)
      grid(columns:(auto,1fr),column-gutter:6pt,row-gutter:21pt,
        ..row("论文题目：",title-cn,n:18pt),
        ..row(if pro{"专业学位类别（领域）："}else{"专业名称："},if pro{[#g("profession") #g("field")]}else{discipline},n:18pt),
        ..row("研究方向：",g("research"),n:18pt))
    })
  }else{
    page(..sheet,header:none,footer:none,numbering:none,fill:if phd and g("color_print")==true{rgb("#dbeaf4")}else{none},{
      align(right,text([学　　号：#p("student_id")#linebreak()学校代码：10336],size:10.5pt))
      v(5pt);align(center,image("wordmark.png",width:124.55mm));v(5pt)
      align(center,image("seal.png",width:28.63mm));v(11pt)
      cen(degree+"学 位 论 文",n:26pt,font:zh-sans,w:"bold");v(6pt)
      cen(if pro{"（专业学位）"}else{"（学术学位）"},n:16pt,w:"bold")
      if detailed{v(4pt);cen([详细摘要],n:16pt,font:zh-sans,w:"bold")}
      v(1fr)
      grid(columns:(auto,1fr),column-gutter:5pt,
        ..row("论文题目：",title-cn,n:16pt))
      v(1fr)
      let base=(("作者姓名：",author),("指导教师：",p("advisor")))
      let coa=if p("coadvisor")!=""{(("第二导师：",p("coadvisor")),)}else{()}
      let fields=if pro{(("专业学位类别：",discipline),("专业领域：",g("field")))}else{(("专业名称：",discipline),)}
      let rows=base+coa+fields+(("所在学院：",p("department")),("完成时间：",g("date")))
      align(center,grid(columns:(auto,86mm),column-gutter:4pt,row-gutter:7pt,
        ..rows.map(((k,v))=>row(k,v)).flatten()))
      v(7pt)
    })
    if not detailed{
      leaf({
        v(35mm);cen("杭州电子科技大学"+degree+"学位论文",n:22pt,font:zh-sans,w:"bold")
        v(1fr);cen(title-cn,n:24pt,font:zh-sans,w:"bold");v(1fr)
        align(center,grid(columns:(auto,92mm),column-gutter:6pt,row-gutter:13pt,
          ..row("研 究 生：",author,f:zh-kai,n:16pt),
          ..row("指导教师：",p("advisor"),f:zh-kai,n:16pt)))
        v(1fr);cen(g("date"),n:14pt,font:zh-kai);v(15mm)
      })
      leaf({
        v(35mm);cen([Dissertation Submitted to Hangzhou Dianzi University#linebreak()for the Degree of #degree-en],n:22pt,font:latin-serif,w:"bold")
        v(1fr);cen(g("title_en"),n:24pt,font:latin-serif,w:"bold");v(1fr)
        align(center,grid(columns:(auto,92mm),column-gutter:6pt,row-gutter:13pt,
          text("Candidate:",font:latin-serif,weight:"bold",size:16pt),text(p("author_en"),font:latin-serif,weight:"bold",size:16pt),
          text("Supervisor:",font:latin-serif,weight:"bold",size:16pt),text(p("advisor_en"),font:latin-serif,weight:"bold",size:16pt)))
        v(1fr);cen(g("date_en"),n:14pt,font:latin-serif,w:"bold");v(15mm)
      })
      if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
      else{leaf({
        v(10mm);cen([杭州电子科技大学#linebreak()学位论文原创性声明和使用授权说明],n:14pt,w:"bold")
        v(12pt);cen([原创性声明],n:14pt)
        v(8pt)
        [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。]
        parbreak()
        [申请学位论文与资料若有不实之处，本人承担一切相关责任。]
        v(12pt);align(right,[论文作者签名：　　　　　　日期：　　年　月　日]);v(16mm)
        cen([学位论文使用授权说明],n:14pt);v(8pt)
        [本人完全了解杭州电子科技大学关于保留和使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属杭州电子科技大学。本人保证毕业离校后，发表论文或使用论文工作成果时署名单位仍然为杭州电子科技大学。学校有权保留送交论文的复印件，允许查阅和借阅论文；学校可以公布论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存论文。（保密论文在解密后遵守此规定）]
        v(12pt);align(right,[论文作者签名：　　　　　　日期：　　年　月　日#linebreak()指导教师签名：　　　　　　日期：　　年　月　日])
      })}
    }
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:if l==1{16pt}else{4pt},spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{32pt}else{6pt},below:if l==1{16pt}else{6pt},sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f)=if x.len()>0{
    v(20pt);block({set par(first-line-indent:0pt,justify:false);text(tag,font:f,weight:"bold");x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:5.4mm,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"，",zh-sans)})}
  if "abstract-en" in slots{
    title(text([ABSTRACT],font:latin-serif),{
      set text(font:latin-serif)
      slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list.map(lower),", ",latin-serif)
    })
  }
  show outline.entry:it=>block(above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
    link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
  })
  if body.any(root){title([目录],outline(title:none,depth:3,indent:1em),listed:false)}
  new();counter(page).update(1);[#metadata(none)<hdu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0
    for x in xs{
      if root(x){
        if not app{new()}
        i+=1
        counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let h=heading([附录#numbering("A",i)　#x.body],level:1,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A.1"}else{"1.1"}
        set math.equation(numbering:k=>[（#numbering(f,j,k)）])
        set figure(numbering:k=>numbering(f,j,k))
        x
      }
    }
  }
  series(body)
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    let k=xs.position(root)
    if k==none{heading([附录],numbering:none);series(xs,app:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      series(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),app:true)
    }
  }
  if "symbols" in slots{title([符号说明],slots.symbols)}
  if not anonymous and "publications" in slots{title([作者在读期间发表的学术论文及参加的科研项目],slots.publications)}
  if not anonymous and p("ai_declaration")!=""{new();oni-embed-pdf-pages(p("ai_declaration"),pages:(1,))}
  if not anonymous and p("ai_disclosure")!=""{new();oni-embed-pdf-pages(p("ai_disclosure"),pages:range(1,calc.max(1,meta.at("ai_disclosure_pages",default:1))+1))}
}
