#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let g(k)={let v=meta.at(k,default:none);if v==none{""}else{str(v)}}
  let blind=meta.is_blind
  let hide(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let song=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let en=latin-serif
  let a4=(paper:"a4",margin:(x:90pt,y:25.4mm))
  let leaf(c)=page(..a4,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  let centered(c,size:16pt,font:hei,weight:"regular")=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let under(c,size:11pt)=block(width:100%,inset:(bottom:1.4pt),stroke:(bottom:.5pt),align(center,text(size:size,c)))
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:0pt,justify:true)
  let compact=(str(meta.title).clusters().len()>35 or g("title_en").clusters().len()>115 or
    hide("advisor").clusters().len()>21 or hide("school").clusters().len()>20)
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    v(12mm)
    centered([本科毕业论文],size:14pt,weight:"bold")
    v(4mm)
    centered([学校代码：10200　 学号：#hide("student_id")],size:11pt,font:song)
    v(3.4mm);line(length:100%,stroke:1pt)
    v(if compact{12mm}else{17mm})
    if blind{v(23.6mm)}else{align(center,image("assets/emblem.png",width:29.2mm,height:23.6mm))}
    v(if compact{5mm}else{8mm})
    centered(meta.title,size:if compact{14pt}else{16pt})
    v(3mm)
    centered(g("title_en"),size:if compact{13pt}else{16pt},font:latin-sans)
    v(if compact{10mm}else{13mm})
    let items=(("作　　者",if names.len()==0{""}else{names.join("、")}),("指导教师",hide("advisor")),("所在学院",hide("school")),
      ("所学专业",g("major")),("研究方向",g("field")),("撰写语种",g("writing_language")),("论文类型",g("thesis_type")))
    align(center,block(width:79mm,grid(columns:(26mm,1fr),row-gutter:5pt,align:left+horizon,
      ..items.map(((k,val))=>(text(size:11pt,k),under(val,size:if compact and val.clusters().len()>20{9.5pt}else{11pt}))).flatten())))
    v(1fr)
    if not blind{
      align(center,stack(dir:ltr,spacing:1mm,align(horizon,image("assets/wordmark.png",width:37mm)),align(horizon,text(size:10.5pt,[学位评定委员会]))))
    }
    v(4.5mm);centered(g("completion"),size:14pt,font:song)
    v(30mm)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(38mm);centered([独　创　性　声　明],font:song,weight:"bold");v(13mm)
      set text(size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7pt,justify:true)
      pad(left:10pt,par([本人郑重声明：所提交的毕业论文是本人在导师指导下独立进行研究工作所取得的成果。据我所知，除了特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果。对本人的研究作出重要贡献的个人和集体，均已在文中做了明确的说明。在毕业论文撰写过程中，严格遵守学术道德规范与学校相关规定，秉持诚信原则，独立完成毕业论文，坚决杜绝抄袭、剽窃、伪造数据、AI生成论文等一切学术不端行为。本声明的法律后果由本人承担。]))
      v(13mm)
      align(center,grid(columns:(auto,36mm,auto,27mm),align:center+horizon,[论文作者签名：],under([　]),[　日期：],under([　])))
    })}
  }
  let prefix(..n)={
    let a=n.pos();let x=a.last()
    if a.len()==1{[#numbering("一",x)、]}else if a.len()==2{[（#numbering("一",x)）]}else if a.len()==3{[#(x).]}else if a.len()==4{[（#x）]}else{numbering("①",x)}
  }
  let summary-title=[摘    要]
  let English-title=[Abstract]
  let outline-title=[目    录]
  let section-name=c=>plain(c).replace(regex("\\s+"),"")
  let folio(style)=context align(center,text(counter(page).display(style),font:en,size:10.5pt))
  set heading(numbering:prefix)
  show heading:it=>context{
    let d=it.level
    let sz=(16pt,14pt,12pt,12pt).at(d - 1,default:10.5pt)
    let num=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    let al=if d==1{center}else{left}
    set par(first-line-indent:0pt,leading:sz*.25,justify:false)
    align(al,block(sticky:true,above:if d==1{48pt}else if d<=3{6pt}else{0pt},below:if d==1{24pt}else{3pt},
      text([#if d>1{h(2em)}#num#it.body],font:if d<=2{hei}else{song},size:sz,
        weight:if d==3 or it.body==English-title{"bold"}else{"regular"})))
  }
  show outline.entry:it=>link(it.element.location(),block(spacing:3pt,par(first-line-indent:0pt,leading:3pt,[
    #set text(font:if it.level==1{hei}else{song},size:12pt)
    #h((it.level - 1) * 1em)#it.prefix()#it.body()#h(.4em)#box(width:1fr,repeat[.])#h(.4em)#it.page()
  ])))
  let summary(en-lang,c,ks)={
    heading(if en-lang{English-title}else{summary-title},numbering:none)
    set text(font:if en-lang{en}else{song},lang:if en-lang{"en"}else{"zh"},size:12pt)
    set par(leading:3pt)
    c
    if ks.len()>0{
      v(12pt)
      par(hanging-indent:if en-lang{5.95em}else{0pt},[
        #strong(if en-lang{[Key words: ]}else{[关键词：]})#ks.join(if en-lang{"; "}else{"；"})
      ])
    }
  }
  set page(..a4,header:none,numbering:"I",footer:folio("I"),footer-descent:20%)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{summary(false,slots.abstract,meta.keywords_list);new()}
  if "abstract-en" in slots{summary(true,slots.at("abstract-en"),meta.keywords_en_list);new()}
  context if query(heading).any(h=>h.outlined and h.level<=3 and h.body!=outline-title){
    heading(outline-title,numbering:none,outlined:false);outline(depth:3,title:none);new()
  }
  let hdr=if blind{none}else{block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),
    centered([东北师范大学学士学位论文],font:hei,size:12pt))}
  set page(..a4,numbering:"1",header:hdr,header-ascent:23%,footer:folio("1"),footer-descent:20%)
  counter(page).update(1)
  let note-display(n)=context{
    let notes=query(footnote).filter(o=>o.has("body"))
    let item=notes.at(n - 1,default:none)
    if item==none{numbering("①",n)}else{numbering("①",notes.slice(0,n).filter(o=>o.location().page()==item.location().page()).len())}
  }
  set footnote(numbering:note-display)
  set footnote.entry(indent:0pt,gap:2pt)
  show footnote.entry:set text(font:song,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,justify:false)
  show footnote.entry:it=>{
    let loc=it.note.location()
    [#link(loc,note-display(counter(footnote).at(loc).first()))#h(.65em)#it.note.body]
  }
  let chapter=counter("nenu-chapter")
  let appendix=counter("nenu-appendix")
  let locnum(n,loc,equation:false)={
    let a=appendix.at(loc).first()
    if a>0{numbering(if equation{"A-1"}else{"A.1"},a,n)}else{
      numbering(if equation{"1-1"}else{"1.1"},calc.max(1,chapter.at(loc).first()),n)
    }
  }
  let fig-num(n)=locnum(n,here())
  show figure.where(kind:image):set figure(numbering:fig-num,supplement:[图])
  show figure.where(kind:table):set figure(numbering:fig-num,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:9pt,below:9pt)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:(10.5pt / 4),justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header and not it.children.any(x=>x.func()==table.hline or x.func()==table.footer){
        let loc=f.location()
        let row=table.cell(x:0,colspan:it.columns.len(),inset:0pt,context if here().page()>loc.page(){
          let n=locnum(counter(figure.where(kind:table)).at(loc).first(),loc)
          block(below:6pt,align(center,text([续表#n  #f.caption.body],font:song,size:10.5pt)))
        })
        table(columns:it.columns,align:center+horizon,inset:(x:5pt,y:4pt),stroke:none,
          table.header(row,table.hline(stroke:1.5pt),..head.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.footer(table.hline(stroke:1.5pt)))
      }else{it}
    }
    f
  }
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:(10.5pt / 4))
  show math.equation.where(block:true):set math.equation(numbering:n=>[（#locnum(n,here(),equation:true)）],number-align:right,supplement:none)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let first=true
  let ai=()
  let take=false
  let ai-name="关于人工智能（AI）工具使用的说明"
  let special=(ai-name,"关于人工智能(AI)工具使用的说明","AI工具使用说明")
  let body=()
  for node in kids(slots.body){
    if node.func()==heading and node.depth==1{
      take=special.contains(section-name(node.body))
      if not take{body.push(node)}
    }else if take{ai.push(node)}else{body.push(node)}
  }
  for node in body{
    if node.func()==heading and node.depth==1{
      if not first{new()}
      chapter.step();reset();first=false
    }
    node
  }
  let end(t,c)={new();heading(t,numbering:none);c}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){end([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:(10.5pt / 4),entry-spacing:0pt))}
  end([#ai-name],{
    if ai.len()>0{ai.join()}
    else{
      if g("ai_note")!=""{par(g("ai_note"));v(7pt)}
      if meta.at("ai_table",default:true)==true{
        set text(size:10.5pt)
        table(columns:(8%,15%,23%,20%,17%,17%),align:center+horizon,
          table.header([序号],[使用环节],[工具名称/版本],[具体功能],[使用时间段],[生成内容页码]),
          ..range(30).map(i=>[　]))
      }
    }
  })
  if "appendix" in slots{
    let a=0
    let sec=kids(slots.appendix)
    let first=sec.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first!=none and first>0{
      let prefix=sec.slice(0,first)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      sec=anchor+(sec.at(first),)+prefix+sec.slice(first+1)
    }
    if first==none{
      new();a=1;appendix.update(a);reset();counter(heading).update((a,));heading([附录A],numbering:none)
    }
    for x in sec{
      if x.func()==heading and x.depth==1{
        a+=1;new();appendix.update(a);reset();counter(heading).update((a,));labeled(heading([附录#numbering("A",a)  #(x).body],numbering:none),target:x.at("label",default:none))
      }else if x.func()==heading{labeled(heading(x.body,level:x.depth,numbering:(..ns)=>numbering("A.1",..ns.pos())),target:x.at("label",default:none))}else{x}
    }
  }
  if not blind and "acknowledgements" in slots{end([后  记],slots.acknowledgements)}
  if not blind{
    leaf({set par(spacing:0pt);v(96mm);centered([#text(tracking:.25em)[勤奋创新为人师表]],size:24pt,font:zh-sans)})
    if g("archive_pdf")!=""{
      let n=calc.max(1,int(meta.at("archive_pages",default:1)))
      oni-embed-pdf-pages(g("archive_pdf"),pages:range(1,n+1))
    }
  }
}
