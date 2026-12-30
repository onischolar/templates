#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let ug=false
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let a=if blind{()}else{meta.authors.map(x=>x.name)}
  let names=a.join("、")
  let school="暨南大学"
  let degree=if ug{"本科"}else if g("doctoral")==true{"博士"}else{"硕士"}
  let face=zh-serif
  let en=latin-serif
  let sheet=(paper:"a4",margin:if ug{(left:30mm,right:20mm,top:25mm,bottom:25mm)}else{(inside:25mm,outside:20mm,top:25mm,bottom:20mm)})
  let cen(c,n:15pt,f:face,w:"bold")=align(center,block({set par(first-line-indent:0pt,leading:5pt,justify:false);text(c,font:f,size:n,weight:w)}))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let asset(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let new()=pagebreak(weak:true)
  let line-field(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),align(center,{
    set par(first-line-indent:0pt,leading:4pt,justify:false);c
  }))
  let folio(k)=context cen(counter(page).display(k),n:10.5pt,f:en,w:"regular")
  let front-head=cen([暨南大学本科毕业论文（设计）],n:10.5pt,w:"regular")
  let h1(x)=x.func()==heading and x.depth==1
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let xs=nodes(slots.body)
  let chstyle=g("chinese_numbering")==true
  let heading-no(..ns)={
    let z=ns.pos();let i=z.last()
    if chstyle and z.len()==1{[ #numbering("一",i)、]}
    else if chstyle and z.len()==2{[（#numbering("一",i)）]}
    else if chstyle and z.len()==3{[#i、]}
    else if chstyle and z.len()==4{[（#i）]}
    else{numbering("1.1",..z)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:if ug{14pt}else{12pt},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:if ug{18.5pt}else{6pt},spacing:0pt,justify:true)
  set heading(numbering:heading-no)
  show heading:h=>{
    let s=h.level
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    let n=if ug{if s==1{15pt}else{14pt}}else{(15pt,14pt,12pt).at(s - 1,default:12pt)}
    let z=text(h,font:face,size:n,weight:"bold")
    align(if h.numbering==none and ug{center}else{left},block(sticky:true,above:8pt,below:8pt,z))
  }
  let part(t,c)=if c!=[]{new();heading(t,numbering:none);c}
  let kw(k,x,sep)=if x.len()>0{v(if ug{17pt}else{8pt});par([#strong(k)#x.join(sep)])}
  let no-head(c)=heading(c,numbering:none,supplement:[JNU outline])
  show heading.where(supplement:[JNU outline]):h=>box(width:0pt,height:0pt)
  if p("cover_pdf")!=""{asset("cover_pdf")}
  leaf({
    if p("disclose_date")!=""{align(left,[涉及内部事项，公开日期：#p("disclose_date")])}
    v(8mm);cen(school+degree+"学位论文",n:26pt)
    v(14mm)
    let identity=if p("applicant_kind")=="" or names==""{names}else{names+"（"+p("applicant_kind")+"）"}
    let fieldrows=(("题名（中英对照）：",block({text(meta.title);if g("title_en")!=""{parbreak();text(g("title_en"),font:latin-serif)}})),
      ("作者姓名：",identity),("指导教师姓名及学位、职称：",p("advisor")),("学科、专业名称：",g("major")),
      ("学位类型：",g("degree_category")),("论文提交日期：",g("submit_date")),("论文答辩日期：",p("defense_date")),
      ("答辩委员会主席：",p("chair")),("论文评阅人：",p("reviewers")),
      (if g("doctoral")==true{"学位授予单位和日期："}else{"学位授予单位和年月："},g("degree_date")))
    set text(font:face,size:15pt)
    grid(columns:(46mm,1fr),row-gutter:14pt,column-gutter:3pt,align:left+horizon,
      ..fieldrows.map(((a,b))=>(text(a),line-field(b))).flatten())
  })
  if not blind{
    if p("statement_pdf")!=""{asset("statement_pdf")}
    else{leaf({
      v(10mm);cen([独　创　性　声　明],n:20pt)
      v(9pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得暨南大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(12pt);align(left,[学位论文作者签名：　　　　　　　　签字日期：　　　年　　月　　日])
      v(28pt);cen([学位论文版权使用授权书],n:20pt);v(9pt)
      [本学位论文作者完全了解暨南大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权暨南大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      par([（保密的学位论文在解密后适用本授权书）]);v(15pt)
      align(left,[学位论文作者签名：　　　　　　　　导师签名：]);v(6pt)
      align(left,[签字日期：　　　年　　月　　日　　签字日期：　　　年　　月　　日])
      v(15pt);align(left,[学位论文作者毕业后去向：]);v(5pt)
      align(left,[工作单位：　　　　　　　　　　　　电话：]);v(5pt)
      align(left,[通讯地址：　　　　　　　　　　　　邮编：])
    })}
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:5mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:if ug{18.5pt}else{6pt},spacing:if ug{18.5pt}else{6pt},justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    if ug{
      cen(meta.title,n:18pt);v(12pt)
      par([#strong([\[摘　要\] ])#slots.abstract])
    }else{no-head([中文摘要]);heading([摘　要],numbering:none,outlined:false);slots.abstract}
    kw(if ug{[\[关键词\] ]}else{[关键词：]},meta.keywords_list,if ug{"；"}else{"，"})
    new()
  }
  if "abstract-en" in slots{
    {set text(font:en,lang:"en")
    if ug{
      if g("title_en")!=""{cen(g("title_en"),n:18pt,f:en);v(12pt)}
      par([#strong([Abstract: ])#slots.at("abstract-en")])
    }else{no-head([英文摘要]);heading([Abstract],numbering:none,outlined:false);slots.at("abstract-en")}
    kw([Keywords: ],meta.keywords_en_list,if ug{"; "}else{", "})}
    new()
  }
  let is-main(x)={let m=query(<jnu-main>).at(0,default:none);m!=none and x.page()>=m.location().page()}
  if xs.any(h1){
    new()
    if ug and g("print_duplex")==true{pagebreak(weak:true,to:"odd")}
    if not ug{no-head([目录])}
    cen([目　录],n:18pt);v(12pt)
    show outline.entry:it=>{
      let x=it.element.location()
      link(x,it.indented(it.prefix(),[
        #set text(size:if ug{14pt}else{12pt})
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context {
          let f=if ug or is-main(x){"1"}else{"I"}
          let n=numbering(f,..counter(page).at(x))
          if ug{text(n,font:en)}else{[(#text(n,font:en))]}
        }
      ]))
    }
    outline(title:none,depth:if ug{4}else{2},indent:if ug{1em}else{2em})
  }
  if g("lists")==true and xs.any(h1){
    new();cen([插图清单]);outline(title:none,target:figure.where(kind:image))
    new();cen([附表清单]);outline(title:none,target:figure.where(kind:table))
  }
  new()
  set page(..sheet,header:if blind and not ug{none}else{cen(if ug{meta.title}else{school+degree+"学位论文"},n:10.5pt,w:"regular")},
    header-ascent:7mm,footer:folio("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<jnu-main>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:86%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular")
        })})
        table(columns:(1fr,)*n,table.header(c,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
  }
  set math.equation(supplement:[式],number-align:right)
  set footnote(numbering:"1")
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if not ug
  show footnote.entry:n=>if ug{n}else{[]}
  let nt=counter("jnu-endnote")
  show footnote:n=>if ug{n}else{
    nt.step()
    context{
      let i=nt.get().first()
      [#metadata((i,n.body))<jnu-endnote>]
      link(label("jnu-endnote-"+str(i)),super([注#i]))
    }
  }
  let notes=context if query(<jnu-endnote>).len()>0{
    new();heading([尾注],numbering:none)
    for q in query(<jnu-endnote>){
      let (i,b)=q.value
      [#metadata(i)#label("jnu-endnote-"+str(i))]
      block({set par(first-line-indent:0pt);link(q.location(),[注#i]);h(1em);b})
    }
  }
  let chapters(items,app:false)={
    let j=0
    if app and not items.any(h1){j=1;new();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);heading([附录 A],numbering:none)}
    for x in items{
      if h1(x){
        new();j+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if app{
          let h=heading([附录 #numbering("A",j)#h(1em)#text(size:0pt)[ ]#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=if app{numbering("A",calc.max(1,j))}else{str(calc.max(1,j))}
        if app{set heading(numbering:(..ns)=>numbering("A.1",..ns.pos()));set figure(numbering:n=>k+"-"+str(n));set math.equation(numbering:n=>"（"+k+"-"+str(n)+"）");x}
        else{
          set figure(numbering:n=>k+"-"+str(n))
          set math.equation(numbering:n=>"（"+k+"-"+str(n)+"）")
          x
        }
      }
    }
  }
  chapters(xs)
  if not ug{notes}
  if slots.bibliography!=none and slots.bibliography!=[]{
    part([参考文献],render-bib(slots.bibliography,size:if ug{12pt}else{10.5pt},leading:if ug{10pt}else{6pt},entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(h1)
    if k==none{chapters(xs,app:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      chapters(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),app:true)
    }
  }
  if not ug{part([索引],slots.at("index",default:[]))}
  if not blind and not ug{part([在学期间发表论文清单],slots.at("publications",default:[]))}
  if not blind{part(if ug{[致谢]}else{[后记]},slots.at("acknowledgements",default:[]))}
  if p("back_cover_pdf")!=""{new();asset("back_cover_pdf")}
}
