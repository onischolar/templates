#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let sw(k)=meta.at(k,default:false)
  let pro=sw("professional")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let author=ns.join("、")
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm))
  let leaf(c,fill:none)=page(..paper,header:none,footer:none,numbering:none,fill:fill,c)
  let vback()=if sw("print_versos"){leaf([])}
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let chapter(..p)=if p.pos().len()==1{[第#p.pos().first()章]}else{numbering("1.1",..p.pos())}
  let col=if pro and g("degree_type")=="教育"{rgb("#dcecf8")}else{rgb("#e9d5c6")}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(1fr,1fr),[索取号：#g("accession")],align(right,[密级：#g("classification")]))
    v(1fr)
    align(center,image("wordmark.png",width:92mm))
    v(11pt);cen([#(if pro and g("degree_type")!=""{g("degree_type")})硕 士 学 位 论 文],n:24pt)
    v(.9fr);cen(meta.title,n:24pt);v(.85fr)
    let study=if pro{(("专业学位领域：",g("degree_field")),)}else{(("一级学科：",g("major")),("二级学科：",g("major2")))}
    let rows=(("研究生：",author),("指导教师：",p("advisor")),
      ..(if p("coadvisor")!=""{(("",p("coadvisor")),)}else{()}),
      ("培养单位：",p("college")),..study,("完成时间：",g("completion")),("答辩时间：",p("defense")))
    align(center,block(width:122mm,grid(columns:(45mm,1fr),row-gutter:6pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,size:14pt,weight:"bold"),block(width:100%,stroke:(bottom:.4pt),
        inset:(bottom:2pt),cen(v,n:14pt,f:face)))).flatten())))
    v(.8fr);align(center,image("crest.png",width:22mm))
  },fill:col);vback()
  if not blind{
    if sw("spine"){
      leaf(align(center+horizon,block(width:20mm,height:215mm,{
        let s="硕士学位论文"+(if pro{g("degree_field")}else{g("major2")})+author+"南京师范大学"
        for c in s.clusters(){block(height:16pt,cen(c,n:14pt,f:zh-fangsong,w:"regular"))}
      })),fill:col)
    }
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,));vback()}
    else{
      leaf({
        set par(leading:12pt,spacing:12pt)
        align(right,[姓名：#author　学号：#p("student_id")])
        v(22pt);cen([学位论文独创性声明],n:22pt,f:face);v(10pt)
        [本人郑重声明：所提交的学位论文是本人在导师指导下进行的研究工作和取得的研究成果。本论文中除引文外，所有实验、数据和有关材料均是真实的。本论文中除引文和致谢的内容外，不包含其他人或其它机构已经发表或撰写过的研究成果。其他同志对本研究所做的贡献均已在论文中作了声明并表示了谢意。]
        v(16pt);align(right,[学位论文作者签名：＿＿＿＿　日期：＿＿＿＿])
        v(26pt);cen([学位论文使用授权声明],n:22pt,f:face);v(10pt)
        [研究生在校攻读学位期间论文工作的知识产权单位属南京师范大学。学校有权保存本学位论文的电子和纸质文档，可以借阅或上网公布本学位论文的部分或全部内容，可以采用影印、复印等手段保存、汇编本学位论文。学校可以向国家有关机关或机构送交论文的电子和纸质文档，允许论文被查阅和借阅。]
        v(15pt);[学位论文作者签名：＿＿＿＿　指导教师签名：＿＿＿＿]
        parbreak();[日　期：＿＿＿＿＿＿＿　　　日　期：＿＿＿＿＿＿＿]
      });vback()
    }
  }
  let roman(loc)=not query(<njnu-body>).any(x=>x.location().page()<=loc.page())
  let fmt(loc)=numbering(if roman(loc){"I"}else{"1"},..counter(page).at(loc))
  let hdr=context{
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    if h!=none{
      let t=if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
      cen(t,n:10.5pt,f:face,w:"regular")
      v(2pt);line(length:100%,stroke:.5pt)
    }
  }
  let visible=context if not query(<njnu-verso>).any(x=>x.location().page()==here().page()){hdr}
  let foot=context if not query(<njnu-verso>).any(x=>x.location().page()==here().page()){cen(fmt(here()),n:10.5pt,f:face,w:"regular")}
  let front-new()={
    if sw("print_versos"){pagebreak();counter(page).update(i=>i - 1);[#metadata(none)<njnu-verso>];box(width:1pt,height:1pt);pagebreak()}
    else{new()}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    let s=if l==1 and it.numbering==none{16pt}else{(15pt,14pt,12pt).at(l - 1,default:12pt)}
    set text(font:if it.body==[Abstract]{latin-sans}else{sans},size:s,weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l==1{12pt}else{6pt},below:if l==1{12pt}else{6pt},it))
  }
  let section(t,c,track:true)={new();heading(t,numbering:none,outlined:track);c}
  let kw(t,x,sep)=if x.len()>0{v(5pt);block({set par(first-line-indent:0pt);strong(t);x.join(sep)})}
  let ap-title(letter,c)=[附录 #letter　#c]
  let chapters=nodes(slots.body)
  set page(..paper,header:visible,header-ascent:5mm,footer:foot,footer-descent:4.2mm,numbering:none)
  counter(page).update(1)
  let first=true
  if "abstract" in slots{heading([摘要],numbering:none,outlined:false);slots.abstract;kw([关键词：],meta.keywords_list,"，");first=false}
  if "abstract-en" in slots{
    if not first{front-new()}
    heading([Abstract],numbering:none,outlined:false)
    text(font:latin-serif,lang:"en",slots.at("abstract-en"));kw([Key Words: ],meta.keywords_en_list,", ")
    first=false
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body() #box(width:1fr,it.fill) #context fmt(it.element.location())
  ]))
  if chapters.any(root){
    if not first{front-new()}
    heading([目录],outlined:false,numbering:none)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:1.5em)
    first=false
  }
  if sw("catalogs"){
    if not first{front-new()}
    heading([图目录],numbering:none);outline(title:none,target:figure.where(kind:image))
    front-new();heading([表目录],numbering:none);outline(title:none,target:figure.where(kind:table))
    first=false
  }
  if "symbols" in slots{
    if not first{front-new()}
    heading([符号说明],numbering:none);slots.symbols;first=false
  }
  if not first{front-new()}
  counter(page).update(1);[#metadata(none)<njnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt,f:face))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show quote.where(block:true):set text(font:zh-kai)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6.09pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let j=0
    let k=xs.position(root)
    let xs=if appendix{
      if k==none{(heading([]),)+xs}
      else if k>0{
        let pre=xs.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(xs.at(k),)+pre+xs.slice(k+1)
      }else{xs}
    }else{xs}
    for x in xs{
      if root(x){
        new();reset();j+=1
        if appendix{
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A.1"}else{"1.1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if "appendix" in slots{series(nodes(slots.appendix),appendix:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt))
  }
  if not blind and "publications" in slots{section([在读期间发表的学术论文及研究成果],slots.publications)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
}
