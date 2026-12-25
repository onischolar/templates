#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let doc=g("doctoral")==true
  let degree=if doc{"博士"}else{"硕士"}
  let face=zh-serif+latin-serif
  let black=zh-sans+latin-serif
  let kai=zh-kai+latin-serif
  let en=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,y:25mm))
  let bound=g("duplex")==true
  let new()=pagebreak(weak:true)
  let leaf(c)={page(..sheet,header:none,footer:none,numbering:none,c);if bound{page(..sheet,header:none,footer:none,numbering:none,[])}}
  let ctitle(c,size:16pt,font:black,weight:"bold",above:0pt,below:24pt,leading:8pt)=align(center,block(above:above,below:below,sticky:true,{
    set par(first-line-indent:0pt,leading:leading,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let lines(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  leaf({
    set text(font:kai,size:16pt)
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    grid(columns:(1fr,28mm),align:left+top,
      block([学校代码：10589#linebreak()分　类　号：#g("clc")#linebreak()学　　　号：#if not blind{g("student_id")}#linebreak()密　　　级：#g("secrecy")]),
      image("assets/emblem.png",width:28mm,height:34mm,fit:"contain"))
    v(if doc{16mm}else{11mm})
    align(center,image("assets/wordmark.png",width:77mm,height:20mm,fit:"contain"))
    ctitle([#degree 学位论文],size:42pt,font:face,below:16pt)
    let glyph=meta.title.clusters()
    let width=if glyph.len()>17 and glyph.filter(x=>x >= "一" and x <= "龿").len()*2>=glyph.len(){
      calc.min(148mm,(calc.ceil(glyph.len()/calc.ceil(glyph.len()/17))+1)*26pt)
    }else{148mm}
    align(center,block(width:width,ctitle(meta.title,size:26pt,font:kai,leading:13pt,below:0pt)))
    v(1fr)
    align(center,block(width:105mm,{
      let fields=(("作 者 姓 名：",names.join("、")),("导 师 姓 名：",if blind{""}else{g("advisor")}),("学 科 专 业：",g("major")),("培 养 院 系：",g("school")))
      grid(columns:(46mm,1fr),row-gutter:7pt,align:left+horizon,..fields.map(((k,vv))=>(k,block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),align(center,vv)))).flatten())
    }))
    v(12mm)
    ctitle(if g("date_zh")==""{[年　　月　　日]}else{g("date_zh")},size:16pt,font:kai,weight:"regular",below:0pt)
    v(12mm)
  })
  leaf({
    v(26mm)
    ctitle(if doc{[A Dissertation Submitted to Hainan University for the Degree of Doctor]}else{[A Thesis Submitted to Hainan University for the Degree of Master]},size:22pt,font:en,leading:11pt)
    v(19mm)
    ctitle(g("title_en"),size:20pt,font:en,leading:10pt)
    v(1fr)
    set text(font:en,size:16pt,lang:"en")
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    for (k,vv) in (("By ",if blind{""}else{g("candidate_en")}),("Supervisor: ",if blind{""}else{g("advisor_en")}),("Major: ",g("major_en")),("College: ",g("school_en")),("",g("date_en"))){
      align(center,par(k+vv));v(11pt)
    }
    v(18mm)
  })
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))
      if bound{page(..sheet,header:none,footer:none,numbering:none,[])}
    }else{leaf({
      ctitle(text([海南大学学位论文原创性声明和使用授权说明],tracking:-.08pt),size:22pt,font:face,below:17pt)
      ctitle([原创性声明],size:12pt,font:face,below:8pt)
      par([本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。])
      v(13pt);par([论文作者签名：　　　　　　　　　日期：　　年　　月　　日])
      v(19pt);ctitle([学位论文版权使用授权说明],size:12pt,font:face,below:8pt)
      par([本人完全了解海南大学关于收集、保存、使用学位论文的规定，即：学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。学校可以为存在馆际合作关系兄弟高校用户提供文献传递服务和交换服务。本人授权海南大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。])
      par([保密论文在解密后遵守此规定。])
      v(12pt);par([论文作者签名：　　　　　　　　　导师签名：]);par([日期：　年　月　日　　　　　　　日期：　年　月　日])
      v(17pt);line(length:100%,stroke:(paint:luma(0),thickness:.45pt,dash:"dotted"));v(10pt)
      par([本人已经认真阅读“CALIS 高校学位论文全文数据库发布章程”，同意将本人的学位论文提交“CALIS 高校学位论文全文数据库”中全文发布，并可按“章程”中规定享受相关权益。])
      par([同意论文提交后滞后：□半年、□一年、□二年发布。])
      v(12pt);par([论文作者签名：　　　　　　　　　导师签名：]);par([日期：　年　月　日　　　　　　　日期：　年　月　日])
    })}
  }
  let footer(front:false)=context{
    let n=counter(page).get().first()
    let pos=if front{center}else if calc.odd(n){right}else{left}
    align(pos,text(counter(page).display(if front{"I"}else{"1"}),font:en,size:10.5pt))
  }
  set heading(numbering:"1.1")
  show heading:it=>context{
    let n=it.level
    let sz=(16pt,14pt,12pt,12pt).at(n - 1,default:12pt)
    let fn=if n>=4{face}else{black}
    let text-weight=if n>=4{"regular"}else{"bold"}
    set text(font:fn,size:sz,weight:text-weight)
    set par(first-line-indent:0pt,leading:sz*.5,justify:false)
    let mark=if it.numbering==none{[]}else{[#text(numbering(it.numbering,..counter(heading).at(it.location())),font:en)#h(1em)]}
    if n==1 and it.numbering!=none{v(24pt)}
    align(if n==1{center}else{left},block(sticky:true,above:if n==1{0pt}else{sz},below:if n==1{24pt}else{sz},mark+it.body))
  }
  let fronttitle(title,english:false)={
    if english{set text(size:20pt,font:en,weight:"regular");heading(title,numbering:none)}else{heading(title,numbering:none)}
  }
  show heading.where(level:1):it=>if plain(it.body)=="ABSTRACT"{ctitle(it.body,size:20pt,font:en,weight:"regular",above:24pt)}else{it}
  let summary(title,content,keys,english:false)={
    let f=if english{en}else{face}
    set text(size:if english{16pt}else{12pt},font:f,lang:if english{"en"}else{"zh"})
    set par(leading:if english{4pt}else{6pt},spacing:if english{4pt}else{6pt})
    v(44pt);fronttitle(title,english:english);content
    if keys.len()>0{par([#text(if english{[Key Words: ]}else{[关键词：]},weight:"bold")#keys.join(if english{"; "}else{"；"})])}
  }
  let extract(l,pred)={
    let before=();let picked=();let take=false
    for o in l{
      if o.func()==heading and o.depth==1{take=pred(plain(o.body));if not take{before.push(o)}}
      else if take{picked.push(o)}else{before.push(o)}
    }
    (before,picked)
  }
  let (b,preface)=extract(lines(slots.body),n=>n=="前言")
  let (b,symbols)=extract(b,n=>("符号说明","主要符号表","主要符号说明表").contains(n))
  let (body,ai)=extract(b,n=>("AI 辅助内容清单","AI辅助内容清单").contains(n))
  set page(..sheet,numbering:"I",header:none,footer:footer(front:true),footer-descent:.4mm)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1)
  if preface.len()>0{v(44pt);heading([前言],numbering:none);preface.join();new()}
  if "abstract" in slots{summary([摘要],slots.abstract,meta.keywords_list);new()}
  if "abstract-en" in slots{summary([ABSTRACT],slots.at("abstract-en"),meta.keywords_en_list,english:true);new()}
  v(44pt);ctitle([目录])
  let toc-row(pref,c,p,d,sz:14pt,fn:face)=block(spacing:sz*.5,par(first-line-indent:0pt,leading:sz*.5,[
    #set text(font:fn,size:sz)
    #h((d - 1)*1em)#pref#c#h(.35em)#box(width:1fr,repeat[.])#h(.35em)#p
  ]))
  show outline.entry:it=>link(it.element.location(),toc-row(it.prefix(),it.body(),it.page(),it.level,fn:if it.level==1{black}else{face}))
  outline(title:none,depth:if g("three_toc")==true{3}else{2})
  let app=counter("hainanu-app")
  let ref-number(key,loc)={
    let n=counter(key).at(loc).first()
    let a=app.at(loc).first()
    if a>0{numbering("A1",a,n)}else{numbering("1.1",counter(heading).at(loc).at(0,default:1),n)}
  }
  context for (key,title,prefix) in ((figure.where(kind:image),[图清单],[图]),(figure.where(kind:table),[表清单],[表])){
    let fs=query(key).filter(f=>f.has("caption") and f.caption!=none)
    if fs.len()>=3{
      new();ctitle(title,above:24pt)
      for f in fs{
        let loc=f.location()
        link(loc,toc-row([#prefix #ref-number(key,loc)#h(1em)],f.caption.body,str(counter(page).at(loc).first()),1,sz:10.5pt))
      }
    }
  }
  if symbols.len()>0{new();ctitle([符号说明],above:24pt);set text(size:10.5pt);set par(leading:5.25pt);symbols.join()}
  new()
  let header()=context{
    let first=query(<hainanu-main>)
    let n=if first.len()==0{1}else{here().page() - first.first().location().page() + 1}
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page())
    let last=hs.last(default:none)
    let hh=if calc.odd(n){[海南大学#degree#h(0pt)学位论文]}else if last==none{[]}else{
      if last.numbering==none{last.body}else{[#numbering(last.numbering,..counter(heading).at(last.location()))#h(.7em)#last.body]}
    }
    block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,text(hh,font:face,size:10.5pt)))
  }
  set page(..sheet,header:header(),header-ascent:1mm,numbering:"1",footer:footer(),footer-descent:.4mm)
  counter(page).update(1)
  [#metadata(none) <hainanu-main>]
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry: it=>pad(bottom:12pt,it)
  let figure-number(n)={
    let a=app.get().first()
    if a>0{numbering("A1",a,n)}else{numbering("1.1",counter(heading).get().at(0,default:1),n)}
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:figure-number)
  show figure.where(kind:table):set figure(supplement:[表],numbering:figure-number)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(c=>c.func()==table.hline){
        let n=hdr.children.len()
        let repeat-head=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          block(inset:(bottom:5pt),ctitle([续表#h(1em)表 #ref-number(figure.where(kind:table),f.location())#h(1em)#f.caption.body],size:10.5pt,font:face,weight:"regular",below:3pt))
        })
        table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,stroke:none,
          table.header(repeat-head,table.hline(stroke:.9pt),..hdr.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:.9pt))
      }else{it}
    }
    f
  }
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#figure-number(n))],number-align:right)
  let chapter-seen=false
  let reset-floats()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  for it in body{
    if it.func()==heading and it.depth==1{
      if chapter-seen{new()}
      reset-floats();chapter-seen=true
    }
    it
  }
  let finish(t,c)={new();heading(t,numbering:none);c}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){finish([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:0pt))}
  if "appendix" in slots{
    let ix=0
    let appendix=lines(slots.appendix)
    let first=appendix.position(it=>it.func()==heading and it.depth==1)
    if first!=none and first>0{
      let intro=appendix.slice(0,first)
      let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
      appendix=anchor+(appendix.at(first),)+intro+appendix.slice(first+1)
    }
    if not appendix.any(it=>it.func()==heading and it.depth==1){
      new();ix=1;app.update(ix);reset-floats();counter(heading).update((ix,))
      heading([附录 A],numbering:none)
    }
    for it in appendix{
      if it.func()==heading and it.depth==1{
        ix+=1;new();app.update(ix);reset-floats()
        counter(heading).update((ix,))
        preserve-heading(it,heading([附录 #numbering("A",ix)　#it.body],numbering:none))
      }else if it.func()==heading and it.depth>1{
        preserve-heading(it,heading(it.body,level:it.depth,numbering:(..ns)=>numbering("A.1",..ns.pos())))
      }else{it}
    }
  }
  if not blind and "publications" in slots{finish([攻读#degree 学位期间取得的成果],slots.publications)}
  if not blind and "acknowledgements" in slots{finish([致谢],slots.acknowledgements)}
  if ai.len()>0{finish([AI 辅助内容清单],ai.join())}
  if not blind and g("spine")==true{
    new()
    page(width:26mm,height:297mm,margin:(x:3mm,y:30mm),header:none,footer:none,numbering:none,{set par(spacing:0pt);
      for (strv,budget) in ((meta.title,380pt),(names.join("、"),154pt),("海南大学",102pt)){
        let chars=str(strv).clusters();let nr=int(calc.floor(budget/18pt))
        block(height:budget,width:100%,align(center+top,grid(columns:(1fr,)*calc.max(1,calc.ceil(chars.len()/nr)),column-gutter:2pt,
          ..range(0,chars.len(),step:nr).map(n=>grid(columns:(1fr,),rows:(18pt,)*calc.min(chars.len()-n,nr),..chars.slice(n,calc.min(chars.len(),n+nr)).map(c=>align(center+horizon,text(c,size:12pt,font:face))))))))
      }
    })
  }
}
