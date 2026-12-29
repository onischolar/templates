#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)={let v=meta.at(k,default:none);if v==none{""}else{str(v)}}
  let on(k)=meta.at(k,default:false)==true
  let blind=meta.is_blind
  let hide(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let author=if names.len()>0{names.join("、")}else{""}
  let kind=g("degree_type")
  let doctoral=kind=="doctor"
  let prof=kind=="professional"
  let degree=if doctoral{"博士"}else{"硕士"}
  let human=g("headings")=="humanities"
  let song=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let en=latin-serif
  let kai=zh-kai
  let sheet=(paper:"a4",margin:25mm)
  let new()=pagebreak(weak:true)
  let children(x)=if x.func()==[].func(){x.children}else{(x,)}
  let plain(x)=if x.has("text"){str(x.text)}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let ctr(c,size:16pt,font:hei,weight:"bold")=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:8pt,justify:false);text(c,size:size,font:font,weight:weight)
  }))
  let leaf(c,fill:none)=page(..sheet,numbering:none,header:none,footer:none,fill:fill,{set par(spacing:0pt);c})
  let field(k,v)=block(width:100%,inset:(bottom:1.5pt),stroke:(bottom:.55pt),align(center,v))
  let rows(a,cols:(38mm,1fr),gap:14pt)=grid(columns:cols,row-gutter:gap,align:left+horizon,
    ..a.map(((k,v))=>(k,field(k,v))).flatten())
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let title=meta.title
  let subtitle=g("subtitle")
  let compact=(str(title).clusters().len()>36 or subtitle.clusters().len()>30 or g("title_en").clusters().len()>130 or
    hide("advisor").clusters().len()>23 or hide("research").clusters().len()>26)
  let course=if g("attendance")=="parttime"{[□全日制　☑非全日制]}else if g("attendance")=="fulltime"{[☑全日制　□非全日制]}else{[□全日制　□非全日制]}
  if blind{
    leaf({
      set par(first-line-indent:0pt,leading:7pt,justify:false)
      if prof{align(left,text(size:12pt,course))}
      v(49mm)
      ctr([浙江省#degree 学位论文],size:28pt,font:song)
      if prof{v(8pt);ctr([（专业学位）],size:18pt,font:song)}
      v(26mm)
      let a=(("论文题目：",title),(
        if prof{"专业学位类别及领域："}else{"授予学位学科专业："},if prof{g("major")+" "+g("subject")}else{g("major")}),
        (if prof{"专业类别代码："}else{"学科专业代码："},g("code")),("研究方向：",g("research")))
      set text(size:16pt,font:song)
      rows(a,cols:(56mm,1fr),gap:23pt)
    })
  }else{
    leaf({
      set par(first-line-indent:0pt,leading:7pt,justify:false)
      grid(columns:(1fr,1fr),text(size:12pt,[密级：#g("secrecy")]),
        align(right,text(size:12pt,[中图分类号：#g("classification")])))
      if prof{v(2mm);text(size:12pt,course)}
      v(if compact{7mm}else if doctoral{8mm}else{15mm})
      align(center,stack(dir:ltr,spacing:0pt,align(horizon,image("assets/emblem-cover.png",width:23mm)),
        align(horizon,image("assets/wordmark.png",width:116mm))))
      v(if compact{6mm}else{11mm})
      ctr([#degree 学位论文],size:30pt,font:song)
      if prof{v(3pt);ctr([（专业学位）],size:16pt,font:song)}
      v(if compact{10mm}else{17mm})
      let a=(("论文题目：",text(size:if compact{14pt}else{16pt},font:hei,weight:"bold",[
        #title#if subtitle!=""{linebreak();[——#subtitle]}
      ])),("作者姓名：",text(font:kai,weight:"bold",author)))
      if prof{a+=(("专业学位类别：",g("major")),("专业学位领域：",g("subject")))}
      else{a.push(("学科专业：",g("major")))}
      a+=(("研究方向：",hide("research")),("指导教师：",hide("advisor")))
      set text(size:16pt,font:kai)
      rows(a,gap:if compact{9pt}else{16pt})
      v(1fr)
      ctr([提交日期： #if g("date")==""{[　　年　　月]}else{g("date")}],size:16pt,font:kai)
      v(14mm)
    },fill:if on("show_cover_color"){if doctoral{rgb("#87b5e6")}else if prof{rgb("#fff2a5")}else{white}}else{none})
    leaf({
      set text(font:en,size:15pt,lang:"en")
      set par(first-line-indent:0pt,leading:7pt,justify:false)
      v(11mm)
      ctr([Dissertation Submitted to Zhejiang Gongshang University#linebreak()
        for #if doctoral{[Doctor’s]}else{[Master’s]} Degree of #g("degree_en")],size:16pt,font:en)
      v(if compact{13mm}else{20mm})
      ctr(g("title_en"),font:en,weight:"regular")
      v(if compact{12mm}else{20mm})
      let maj=(g("major_en"),if prof{g("subject_en")}else{""}).filter(x=>x!="").join(" / ")
      rows((("Author:",hide("author_en")),("Major:",maj),("Supervisor:",hide("advisor_en"))),cols:(35mm,1fr),gap:14pt)
      v(1fr)
      align(center,image("assets/emblem-en.png",width:33mm,height:33mm))
      v(7mm)
      ctr([#g("date_en")#linebreak()#hide("school_en")#linebreak()
        Zhejiang Gongshang University#linebreak()Hangzhou, 310018, P. R. China],size:15pt,font:en)
      v(10mm)
    })
  }
  let footer(f)=context align(right,text(counter(page).display(f),font:en,size:10.5pt))
  let hdr=if on("show_header") {align(center,text(title,font:song,size:9pt))}else{none}
  let headnum(..ns)={
    let a=ns.pos();let n=a.last();let l=a.len()
    if human{
      if l==1{[第#numbering("一",n)章]}else if l==2{[第#numbering("一",n)节]}
      else if l==3{[#numbering("一",n)、]}else if l==4{[（#numbering("一",n)）]}
      else if l==5{[#n．]}else{[（#n）]}
    }else if l==1{if on("chapter_word"){[第#n 章]}else{str(n)}}
    else if l<=4{numbering("1.1",..a)}else if l==5{[（#n）]}else{[#n)]}
  }
  set heading(numbering:headnum)
  show heading:it=>context{
    let a=it.level;let s=(16pt,15pt,14pt,12pt).at(a - 1,default:12pt)
    let alignit=if it.numbering==none or (human and a<=2) or (a==1 and on("center_chapter")){center}else{left}
    let mark=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(alignit,block(sticky:true,above:if a==1{20pt}else{8pt},below:if a==1{12pt}else{5pt},
      text([#if human and a>=3{h(2em)}#mark#it.body],font:hei,size:s,weight:if a>=4 or it.numbering==none{"bold"}else{"regular"})))
  }
  let section(t,c)={new();heading(t,numbering:none);c}
  let ca=label("zjgsu-abstract-cn")
  let ea=label("zjgsu-abstract-en")
  let chapter=counter("zjgsu-chapter")
  let outline-prefix(it)=context{
    let f=it.element
    if f.func()==figure{
      let at=f.location()
      let n=counter(figure.where(kind:f.kind)).at(at).first()
      let c=calc.max(1,chapter.at(at).first())
      [#if f.kind==table{[表]}else{[图]} #numbering("1.1",c,n)]
    }else{it.prefix()}
  }
  let labeltitle(c,f)=if c.has("label") and c.label==ca{[中文摘要]}else if c.has("label") and c.label==ea{[英文摘要]}else{f}
  show outline.entry:it=>link(it.element.location(),block(spacing:3pt,par(first-line-indent:0pt,leading:5pt,[
    #set text(font:song,size:12pt)
    #h((it.level - 1)*2em)#outline-prefix(it)#if it.element.func()==figure or it.prefix() not in (none,[]){h(.45em)}
    #labeltitle(it.element,it.body())#h(.5em)#box(width:1fr,repeat[.])#h(.5em)#it.page()
  ])))
  set page(..sheet,numbering:"I",header:hdr,header-ascent:23%,footer:footer("I"),footer-descent:25%)
  counter(page).update(1)
  if "abstract" in slots{
    [#heading([摘要],numbering:none)#ca]
    v(8pt);slots.abstract
    if meta.keywords_list.len()>0{v(12pt);par([#strong[关键词：]#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    [#show heading:set text(font:en)
     #heading(text(font:en,[Abstract]),numbering:none)#ea]
    v(18pt)
    set text(font:en,lang:"en")
    set par(first-line-indent:(amount:4 * .25em,all:true))
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(20pt);par([#strong[Keywords: ]#meta.keywords_en_list.map(lower).join("; ")])}
    new()
  }
  context if on("lof") and query(figure.where(kind:image)).any(f=>f.caption!=none){heading([插图],numbering:none);outline(title:none,target:figure.where(kind:image));new()}
  context if on("lot") and query(figure.where(kind:table)).any(f=>f.caption!=none){heading([表格],numbering:none);outline(title:none,target:figure.where(kind:table));new()}
  if "symbols" in slots{heading([缩写、符号清单和术语表],numbering:none);slots.symbols;new()}
  context if query(heading).any(h=>h.outlined and h.level<=3){
    set page(..sheet,numbering:none,header:hdr,footer:none);ctr([目　　录]);v(24pt);outline(title:none,depth:3);new()
  }
  set page(..sheet,header:hdr,header-ascent:23%,numbering:"1",footer:footer("1"),footer-descent:25%)
  counter(page).update(1)
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,gap:2pt,separator:line(length:30%,stroke:.45pt))
  show footnote.entry:set text(font:song,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show footnote.entry:it=>{
    let loc=it.note.location()
    let n=counter(footnote).at(loc).first()
    [#link(loc,text(font:hei,size:10.5pt,numbering("①",n)))#h(.75em)#it.note.body]
  }
  let fnum(n)=numbering("1.1",calc.max(1,chapter.at(here()).first()),n)
  show ref:it=>context{
    let f=it.element
    if f==none or f.func()!=figure or f.kind not in (image,table){it}
    else{
      let loc=f.location()
      let n=counter(figure.where(kind:f.kind)).at(loc).first()
      let c=calc.max(1,chapter.at(loc).first())
      let prefix=if it.supplement==auto{f.supplement}else{it.supplement}
      link(loc,[#prefix#if prefix not in (none,[]){h(.25em)}#numbering("1.1",c,n)])
    }
  }
  show figure.where(kind:image):set figure(numbering:fnum,supplement:[图])
  show figure.where(kind:table):set figure(numbering:fnum,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header and not it.children.any(x=>x.func()==table.hline or x.func()==table.footer){
        let loc=f.location()
        let row=table.cell(colspan:it.columns.len(),inset:0pt,stroke:none,context if here().page()>loc.page(){
          let n=numbering("1.1",calc.max(1,chapter.at(loc).first()),counter(figure.where(kind:table)).at(loc).first())
          block(width:100%,inset:(bottom:6pt),align(center,text([表 #n#h(1em)#f.caption.body（续）],size:10.5pt,font:song)))
        })
        table(columns:it.columns,align:center+horizon,inset:(x:5pt,y:4pt),stroke:none,
          table.header(row,table.hline(stroke:1.5pt),..head.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.footer(table.hline(stroke:1.5pt)))
      }else{it}
    }
    f
  }
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show math.equation.where(block:true):set math.equation(number-align:right,
    numbering:n=>[(#numbering("1-1",calc.max(1,chapter.at(here()).first()),n))],supplement:none)
  show math.equation.where(block:true):set block(above:7pt,below:7pt)
  let first=true
  for it in children(slots.body){
    if it.func()==heading and it.depth==1{
      if not first{new()}
      chapter.step();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      first=false
    }
    it
  }
  if slots.at("bibliography",default:none)!=none{section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:4pt))}
  if "appendix" in slots or (not blind and "publications" in slots){
    section([附录],{
      if "appendix" in slots{for x in children(slots.appendix){
        if x.func()==heading{preserve-heading(x,heading(x.body,level:calc.max(2,x.depth),numbering:none,outlined:false))}else{x}
      }}
      if not blind and "publications" in slots{heading([攻读学位期间发表的学术论文和科研成果],level:2,numbering:none);slots.publications}
    })
  }
  let signed(t,path,title-link:true)={
    new()
    page(..sheet,margin:0pt,numbering:"1",header:none,footer:none,[
      #show heading: _=>none
      #heading(t,numbering:none,outlined:title-link)
      #place(top+left,image("/"+path.trim("/",at:start),page:1,width:210mm,height:297mm))
      #place(bottom+right,dx:-25mm,dy:-14mm,footer("1"))
    ])
  }
  let signatures()=grid(columns:(1fr,1fr),row-gutter:6pt,[学位论文作者签名：],[导师签名：],
    [签字日期：　　年　月　日],[签字日期：　　年　月　日])
  if not blind{
    if "acknowledgements" in slots{section([后记],slots.acknowledgements)}
    let st=[独创性声明和论文使用授权声明]
    if g("statement_pdf")!=""{signed(st,g("statement_pdf"))}
    else{
      new();[#show heading: _=>none
      #heading(st,numbering:none)]
      ctr([独创性声明],font:song);v(9pt)
      par([本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含本人为获得浙江工商大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。])
      v(14pt);signatures();v(28pt);ctr([关于论文使用授权的说明],font:song);v(9pt)
      par([本学位论文作者完全了解浙江工商大学有关保留、使用学位论文的规定：浙江工商大学有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅，可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并且本人电子文档的内容和纸质论文的内容相一致。])
      v(8pt);par([本论文提交□即日起/□半年/□一年以后，同意发布。]);par([“内部”学位论文在解密后也遵守此规定。])
      v(14pt);signatures()
    }
    let a=g("ai_state")
    let ai-title=if a=="none_used"{[研究生学位论文（实践成果报告）未使用人工智能工具声明]}else{[研究生学位论文（实践成果报告）使用人工智能工具声明]}
    if g("ai_pdf")!=""{signed(ai-title,g("ai_pdf"),title-link:false)}
    else if a in ("none_used","used"){
      new();ctr(ai-title,size:14pt);v(20pt)
      if a=="used"{
        par([本学位论文（实践成果报告）的研究与撰写过程，使用了生成式人工智能辅助工具。现按照要求披露如下：])
        v(9pt);strong[1. 使用的生成式人工智能工具名称及目的]
        par([工具名称：#g("ai_tool")]);par([具体用途：#g("ai_purpose")])
        v(9pt);strong[2. 使用边界与责任说明]
        par([本学位论文（实践成果报告）的核心观点、研究设计、实验方案、论证过程均由本人独立完成；人工智能生成内容均经过本人人工审核、修改与验证，并对其内容负责。本人对论文全部内容的原创性、真实性、学术规范性承担全部责任，不存在由人工智能代写、伪造等学术不端行为。])
        v(9pt);strong[3. 承诺]
        par([本人承诺人工智能工具在学位论文（实践成果报告）中的使用符合国家相关法律法规及学校具体细则要求，不存在不当使用行为，愿意接受审查与监督，并独立承担相应责任和后果。])
      }else{
        par([本学位论文（实践成果报告）的研究与撰写过程未使用任何生成式人工智能工具（指能够根据提示自动生成文本、代码、图表等内容的大模型及其衍生工具）。])
        par([所有内容均基于个人研究、文献阅读及实验数据完成，本人承诺符合学术诚信要求，论文中不存在任何人工智能辅助生成内容。违反本声明所产生的责任与后果，由本人独立承担。])
      }
      v(27pt);align(right,[作者签名：　　　　　　#linebreak()　　年　月　日])
    }
  }
}
