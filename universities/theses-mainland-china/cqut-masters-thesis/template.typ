#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let kai=latin-serif.slice(0,-2)+zh-kai
  let fang=latin-serif.slice(0,-2)+zh-fangsong
  let spec=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:25mm))
  let press=g("print_duplex")==true
  let prof=g("professional")==true
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let plain(x)=page(..spec,header:none,footer:none,numbering:none,x)
  let verso()=if press{plain([])}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text([#c],font:f,size:n,weight:w)
  })
  let label=[重庆理工大学硕士学位论文]
  let major-label=if prof{"专业学位类别"}else{"学科专业"}
  let lines(items,font)=block(inset:(left:30mm,right:6mm),{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    set text(font:font,size:16pt,weight:"bold")
    let colon=if font==latin-serif {[:]} else {[：]}
    grid(columns:(auto,auto,1fr),column-gutter:6pt,row-gutter:3pt,align:left+top,
      ..items.map(((key,val))=>([#key],colon,[#val])).flatten())
  })
  let nums(c,font)={
    set text(font:font,size:14pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,row-gutter:4pt,
      c.at(0),[#g("classification")],c.at(1),[#g("secrecy")],c.at(2),[#p("paper_id")],c.at(3),[#p("student_id")])
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{plain({
    nums(([分 类 号：],[密　级：],[论文编号：],[学　号：]),fang)
    v(43mm);cen(label,n:24pt,f:kai,w:"bold")
    v(16mm);cen(meta.title,n:26pt,f:sans,w:"bold")
    v(31mm);lines((("研 究 生",au.join("、")),("指导教师",(p("advisor"),p("advisor_title")).filter(x=>x!="").join(" ")),
      ("学位类型",if prof{"专业学位"}else{"学术学位"}),(major-label,p("major")),("研究方向",g("research")),("培养单位",p("department")),
      ("论文完成时间",p("completed")),("论文答辩日期",p("defended"))),fang)
  })};verso()
  if not blind and g("title_pdf")!=""{oni-embed-pdf-pages(g("title_pdf"),pages:(1,))}
  else{plain({
    nums(([Category Number:],[Level of Secrecy:],[Serial Number:],[Student Number:]),latin-serif)
    v(43mm);cen([Master’s Dissertation of Chongqing University of Technology],n:16pt,f:latin-serif,w:"bold")
    v(15mm);cen(g("title_en"),n:24pt,f:latin-serif,w:"bold")
    v(29mm);lines((("Postgraduate",p("author_en")),("Supervisor",p("advisor_en")),
      ("Degree Category",if prof{"Professional Degree"}else{"Academic Degree"}),("Specialty",p("major_en")),("Research Direction",g("research_en")),
      ("Training Unit",p("department_en")),("Thesis Deadline",p("completed_en")),("Oral Defense Date",p("defended_en"))),latin-serif)
  })};verso()
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{plain({
      let sign(n)=block({set par(first-line-indent:0pt);[#n：#h(24mm)日期：　年　月　日]})
      cen([重庆理工大学],n:18pt,f:sans,w:"bold")
      cen([学位论文原创性声明],n:18pt,f:sans,w:"bold");v(23pt)
      [本人郑重声明：所呈交的学位论文是本人在导师的指导下，独立进行研究所取得的成果。除文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果、作品。对本文的研究做出重要贡献的集体和个人，均已在文中以明确方式标明。]
      parbreak();[本人承担本声明的法律后果。]
      v(26pt);sign("作者签名");v(31pt)
      cen([学位论文使用授权声明],n:18pt,f:sans,w:"bold");v(22pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权重庆理工大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      parbreak();[本学位论文属于（请在以下相应方框内打“√”）：]
      parbreak();[1.保密□，在　　年解密后适用本授权书。]
      parbreak();[2.不保密□。]
      v(25pt);sign("作者签名");v(12pt);sign("导师签名")
    })};verso()
  }
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt)
  let front-number(loc)={
    let pg=loc.page()
    let skipped=query(<cqut-blank>).filter(x=>x.location().page() < pg).len()
    let e=query(<cqut-single-end>).at(0,default:none)
    let t=query(<cqut-toc>).at(0,default:none)
    let gap=if e!=none and t!=none and pg>=t.location().page(){
      calc.max(0,t.location().page()-e.location().page()-1)
    }else{0}
    numbering("I",counter(page).at(loc).first() - skipped - gap)
  }
  let page-label(loc)={
    let m=query(<cqut-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){counter(page).at(loc).first()}else{front-number(loc)}
  }
  let num(..q)=numbering("1.1",..q.pos())
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level
    let n=(16pt,14pt,12pt,12pt).at(l - 1,default:12pt)
    set text(font:if l >= 4{face}else if it.body==[Abstract]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(above:if l <= 2{24pt}else{12pt},below:if l==1{18pt}else{6pt},sticky:true,it))
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let kw(k,t,f,sep)=if t.len()>0{v(20pt);block({
    set par(first-line-indent:0pt);[#text(k,font:f,weight:"bold")#t.join(sep)]
  })}
  show outline:set par(leading:8pt,spacing:0pt,first-line-indent:0pt)
  show outline.entry:it=>{
    let l=it.level
    let n=(14pt,12pt,10.5pt).at(l - 1,default:10.5pt)
    link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:face,size:n,weight:if l <= 2{"bold"}else{"regular"})
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context page-label(it.element.location())
    ]))
  }
  let front-foot=context{
    let e=query(<cqut-single-end>).at(0,default:none)
    let t=query(<cqut-toc>).at(0,default:none)
    if e==none or t==none or here().page()<=e.location().page() or here().page()>=t.location().page(){
      cen(front-number(here()),n:10.5pt)
    }
  }
  set page(..spec,header:none,footer:front-foot,footer-descent:7mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  counter(page).update(if blind{1}else{2})
  if "abstract" in slots{
    sec([摘　要],{cen(meta.title,n:16pt,f:sans,w:"bold");v(9pt)
      slots.abstract;kw("关键词：",meta.keywords_list,sans,"；")
    })
    if press and "abstract-en" in slots{plain([#metadata(none)<cqut-blank>])}
  }
  if "abstract-en" in slots{
    sec([Abstract],{set text(font:latin-serif,lang:"en")
      cen(g("title_en"),n:16pt,f:latin-serif,w:"bold");v(9pt)
      slots.at("abstract-en");kw("Keywords: ",meta.keywords_en_list,latin-serif,"; ")
    })
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    if press{[#metadata(none)<cqut-single-end>];new();pagebreak(weak:true,to:"odd")}
    else{new()}
    [#metadata(none)<cqut-toc>]
    cen([目　录],n:16pt,f:sans,w:"bold");v(18pt)
    outline(title:none,depth:3,indent:2em)
  }
  if "symbols" in slots{sec([符号说明],{
    set text(size:10.5pt);set par(leading:5.5pt);slots.symbols
  })}
  new()
  let header=context{
    let c=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).at(-1,default:none)
    let t=if calc.even(counter(page).get().first()){label}
    else if c==none{[]}
    else if c.numbering==none{c.body}
    else{[#numbering(c.numbering,..counter(heading).at(c.location())).#c.body]}
    cen(t,n:10.5pt)
  }
  set page(..spec,header:{counter(footnote).update(0);header},header-ascent:9mm,footer:foot("1"),footer-descent:7mm,numbering:none)
  counter(page).update(1);[#metadata(none)<cqut-main>]
  counter(heading).update(0)
  set footnote.entry(separator:line(length:52.5mm,stroke:.5pt))
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),align(right,text([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt)))
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
    if t!=none and t.children.len()<=1+t.columns.len()*3 {block(breakable:false,f)}else{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        show block:set block(breakable:true)
        f.body
      })
    }
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:1.25pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app{
      let first=items.position(is-chapter)
      if first==none{new();restart();k=1;heading([附录 A],numbering:none);counter(heading).update(1)}
      else if first>0{let pre=items.slice(0,first);items=(items.at(first),)+pre+items.slice(first+1)}
    }
    for x in items{
      if is-chapter(x){
        new-chapter();restart();k+=1
        if app{
          counter(heading).update(k - 1)
          let h=heading(x.body,numbering:n=>[附录 #numbering("A",n)],supplement:[节])
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((k,0))
        }else{x}
      }else{
        let j=calc.max(1,k)
        set heading(numbering:if app{"A.1"}else{num})
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if not blind and "acknowledgements" in slots{sec([致　谢],{
    set text(font:fang);set par(leading:4pt);slots.acknowledgements
  })}
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
  if not blind and ("biography" in slots or "publications" in slots){sec([个人简历、在学期间发表的学术论文及取得的研究成果],{
    set text(size:10.5pt);set par(leading:5.5pt)
    slots.at("biography",default:[]);slots.at("publications",default:[])
  })}
  if not blind and g("spine")==true{
    let vertical(x,max)={
      let a=x.clusters()
      let cols=range(0,a.len(),step:max).map(i=>stack(dir:ttb,spacing:1.5pt,
        ..a.slice(i,calc.min(i+max,a.len())).map(c=>text(c,font:fang,size:10.5pt))))
      if cols.len()>0{align(center,grid(columns:(auto,)*cols.len(),column-gutter:2pt,..cols))}
    }
    page(paper:"a4",margin:(y:50mm,x:30mm),header:none,footer:none,numbering:none,{set par(spacing:0pt);
      vertical(meta.title,20);v(1fr);vertical(au.join(" "),10);v(1fr);vertical("重庆理工大学",10)
    })
  }
}
