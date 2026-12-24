#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(left:30mm,top:30mm,right:25mm,bottom:25mm));let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"");let sw(k)=meta.at(k,default:false)
  let blind=meta.is_blind;let phd=g("degree")=="doctor";let pro=g("degree")=="professional_master"
  let eng=false
  let degree=if phd{"博士"}else{"硕士"};let dtype=if pro{"专业学位"}else{"学术学位"}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)};let split-caption(c)={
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
  let root(x)=x.func()==heading and x.at("depth",default:1)==1
  let new()=pagebreak(weak:true);let cen(c,n:16pt,f:zh-sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:5pt,leading:5pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let col=if phd{rgb("#f5e5b3")}else if pro{rgb("#d1e6f3")}else{rgb("#cee7ce")}
  let leaf(c,fill:none)=page(..sheet,fill:fill,header:none,footer:none,numbering:none,c)
  let form(label,value)=(text(label,size:12pt),block(width:100%,stroke:(bottom:.38pt),inset:(bottom:3pt),cen(value,n:12pt,f:face)))
  let secret(k)=if blind{""}else{g(k)}
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    grid(columns:(1fr,1fr,1fr),[分类号 #g("class_code")],[密级 #secret("classification")],[UDC #g("udc")])
    v(18mm)
    if not blind{align(center,grid(columns:(23mm,75mm),column-gutter:3mm,align:center+horizon,image("crest.png",width:23mm),image("wordmark.png",width:75mm)))}
    else{v(23mm)}
    v(6mm);cen(degree+"学位论文",n:22pt,f:face,w:"bold")
    v(1fr)
    for (val,label) in ((meta.title,[（中文题目）]),(g("title_en"),[（英文题目）]),(names.join("、"),[（作者姓名）])){
      cen(val,n:if label==[（中文题目）]{16pt}else{14pt},f:face,w:"bold")
      line(length:69%,stroke:.4pt);cen(label,n:10.5pt,f:face);v(8pt)
    }
    v(.6fr)
    align(center,grid(columns:(28mm,64mm),row-gutter:7pt,align:left+horizon,
      ..form("指导教师",secret("advisor")),..(if secret("coadvisor")!=""{form("副导师",secret("coadvisor"))}else{()}),
      ..form("学　　院",secret("college")),..form("学科专业",g("major")),..form("研究方向",g("research"))))
    v(.55fr);cen(secret("date"),n:12pt,f:face)
  },fill:col)}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      set par(leading:7pt,spacing:7pt)
      v(20mm);cen([独 创 性 声 明],n:16pt);v(12pt)
      [本人声明所呈交的论文是本人在导师指导下独立进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京林业大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(16mm);align(center,[签 名：＿＿＿＿＿＿＿＿　日 期：＿＿＿＿＿＿])
      v(19mm);cen([关于学位论文使用授权的声明],n:16pt);v(12pt)
      [本人完全了解北京林业大学有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属北京林业大学；学校有权保留并向国家有关部门或机构送交论文的纸质版和电子版，允许学位论文被查阅、借阅和复印；学校可以将学位论文的全部或部分内容公开或编入有关数据库进行检索，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。]
      v(20mm);align(center,[签 名：＿＿＿＿　导师签名：＿＿＿＿　日 期：＿＿＿＿])
    })}
    leaf({
      v(8mm);cen([答辩委员会成员信息],n:16pt,w:"bold");v(12pt)
      let people=if g("committee")==""{("",)*8}else{g("committee").split(";")}
      set table(stroke:.45pt,align:center+horizon,inset:6pt)
      table(columns:(13mm,34mm,31mm,1fr),table.header([],strong[姓名],strong[职称],strong[工作单位]),
        ..people.enumerate().map(((i,p))=>{
          let row=p.split("|")
          (if i==0{[主席]}else{[委员]},row.at(0,default:""),row.at(1,default:""),row.at(2,default:""))
        }).flatten())
    })
  }
  let roman(loc)=not query(<bjfu-body>).any(x=>x.location().page()<=loc.page())
  let folio(loc)=numbering(if roman(loc){"I"}else{"1"},..counter(page).at(loc))
  let hdr=context {
    let current=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    let title=if calc.even(counter(page).get().first()){meta.title}else if current!=none{current.body}else{meta.title}
    cen(title,n:10.5pt,f:face)
  }
  let foot=context cen(folio(here()),n:10.5pt,f:latin-serif)
  let chapter(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len() < 4{numbering("1.1",..a)}
    else if a.len()==4{"⑴⑵⑶⑷⑸⑹⑺⑻⑼⑽⑾⑿⒀⒁⒂⒃⒄⒅⒆⒇".clusters().at(n - 1,default:"("+str(n)+")")}
    else if a.len()==5{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(n - 1,default:"("+str(n)+")")}
    else{numbering("a.",n)}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:if l < 3{zh-sans}else{face},size:(16pt,15pt,14pt).at(l - 1,default:14pt),weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l < 3{.5em}else{0pt},below:if l==1{.5em}else{0pt},it))
  }
  let section(t,c,track:true)={new();heading(t,outlined:track,numbering:none);c}
  let keys(t,x)=if x.len()>0{v(7pt);block({set par(first-line-indent:0pt);[ #t #x.join(", ") ]})}
  let ap-title(letter,c)=[附录#letter#h(1em)#c]
  let chapters=nodes(slots.body)
  set page(..sheet,footer:foot,footer-descent:9mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    set par(leading:9pt,spacing:9pt)
    cen([摘要],n:16pt,w:"bold");v(12pt)
    slots.abstract;keys([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots{
    new()
    set text(font:latin-serif,lang:"en",size:10.5pt)
    set par(leading:7.5pt,spacing:7.5pt)
    cen(g("title_en"),n:15pt,f:latin-serif,w:"bold");v(4pt)
    if not blind and g("student_en")!=""{cen([#(if phd{[Doctoral Candidate]}else{[Master Candidate]}) #g("student_en")],n:12pt,f:latin-serif)}
    if g("major_en")!=""{cen([(#g("major_en"))],n:12pt,f:latin-serif)}
    if not blind and g("advisor_en")!=""{cen([Directed by #g("advisor_en")],n:12pt,f:latin-serif)}
    v(10pt);cen([Abstract],n:15pt,f:latin-serif,w:"bold");v(12pt)
    slots.at("abstract-en");text(size:12pt,keys([Key Words: ],meta.keywords_en_list))
  }
  if chapters.any(root){
    new();cen([目　录],n:16pt,f:face);v(8pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body() #box(width:1fr,it.fill) #context folio(it.element.location())
    ]))
    set text(size:10.5pt);set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    outline(title:none,depth:3,indent:1em)
    if sw("lists"){
      section([图表清单],{outline(title:none,target:figure.where(kind:image));outline(title:none,target:figure.where(kind:table))},track:false)
    }
  }
  if "symbols" in slots{section([主要符号对照表],slots.symbols,track:false)}
  new()
  set page(..sheet,header:hdr,header-ascent:9mm,footer:foot,footer-descent:9mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<bjfu-body>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:if eng{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if eng{[Tab.]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([#(if eng{[Tab.]}else{[续表]}) #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))#(if eng{[ (continued)]})],n:10.5pt,f:face)
        })})
        table(columns:it.columns,align:it.align,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(supplement:[式],number-align:right)
  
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
    if appendix and not xs.any(root){new();reset();j=1;heading(ap-title("A",[]),numbering:none)}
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
        let pat=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[（#numbering(if appendix{"A-1"}else{"1-1"},k,i)）])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries;if entries.len()==0{render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
      else{slots.at("bib_manual",default:none);render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,
        leading:5.5pt,entry-spacing:5.5pt,hanging-indent:2em)}
    })
  }
  if "appendix" in slots {
    let xs=nodes(slots.appendix);
    let k=xs.position(root)
    if k==none {
      series(xs,appendix:true)
    } else {
      let p=xs.slice(0,k);
      let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
      let a=if j==none{()}else{(p.at(j),)};
      let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};
      series(a+(xs.at(k),)+intro+xs.slice(k+1),appendix:true)
    }
  }
  if not blind{
    if "biography" in slots{section([个人简介],slots.biography)}
    if "advisor-biography" in slots{section([导师简介],slots.at("advisor-biography"))}
    if "publications" in slots{section([获得成果目录清单],slots.publications)}
    if "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  }else if "achievements-blind" in slots{section([获得成果目录清单],slots.at("achievements-blind"))}
}
