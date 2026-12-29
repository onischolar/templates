#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if blind{""}else{g(k)}
  let thesis=if g("degree")=="doctor"{[博士学位论文]}else{[硕士学位论文]}
  let kind=if g("degree_type")=="professional"{[专业学位]}else{[学术学位]}
  let cw=(..latin-serif,..zh-serif)
  let ch=zh-strong
  let tx(c,size:12pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let title(c,s:16pt,font:ch)=align(center,tx(c,size:s,font:font,weight:"bold"))
  let paper=(paper:"a4",margin:(x:25mm,y:35mm))
  let plain(c)=page(..paper,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
    c
  })
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  plain({
    let rule(c,s:14pt,w:"bold")=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),align(center,tx(c,size:s,weight:w)))
    grid(columns:(31mm,1fr,25mm,1fr),column-gutter:3mm,row-gutter:5pt,align:left+bottom,
      [中图分类号：],rule(g("classification"),s:12pt,w:"regular"),[学校代码：],rule([10341],s:12pt,w:"regular"),
      [UDC 分类号：],rule(g("udc"),s:12pt,w:"regular"),[密　　级：],rule(g("secrecy",default:"无"),s:12pt,w:"regular"))
    v(6mm);align(center,image("school.jpg",alt:"浙江农林大学校徽及中英文校名",width:91mm));v(4mm)
    title(thesis,s:24pt,font:cw);v(4mm);title([（#kind）],font:cw)
    v(13mm)
    grid(columns:(31mm,1fr),column-gutter:3mm,row-gutter:7pt,align:left+bottom,
      tx([中文题目：],size:16pt,weight:"bold"),rule(meta.title,s:16pt),
      tx([英文题目：],size:16pt,weight:"bold"),rule(g("title_en"),s:16pt))
    v(4mm)
    let info(w)=block(width:w,grid(columns:(32mm,1fr),column-gutter:3mm,row-gutter:13pt,align:left+bottom,
      ..(([学生姓名：],names.join("、")),([学　　号：],safe("student_id")),([指导教师：],(safe("supervisor"),safe("supervisor_title")).filter(x=>x!="").join(" ")),
      ([],safe("supervisor_two")),([专业名称：],g("major")),([研究方向：],g("research_field")),([所在学院：],g("college")))
      .map(((a,b))=>(tx(a,size:14pt,weight:"bold"),rule(b))).flatten()))
    context{let width=if measure(info(100mm)).height>260pt{140mm}else{100mm};align(center,info(width))}
    v(1fr);align(center,tx([论文提交日期：#g("date")],size:14pt,weight:"bold"))
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{plain({
      set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
      title([原创性声明]);v(12pt)
      [本人声明所呈交的学位论文，是本人在导师指导下进行研究工作所取得的成果，由本人独立撰写。尽我所知，除了文中作了标注和致谢中已经作了答谢的地方外，论文中不包含其他人发表或撰写过的研究成果，也不包含在浙江农林大学或其他教育机构获得学位或证书而使用过的材料。与我一同对本研究做出贡献的同志，都在论文中做了明确的说明并表示了谢意。如被查有严重侵犯他人知识产权的行为，由本人承担应有的责任。]
      v(14mm)
      let sign()=grid(columns:(1fr,1fr),row-gutter:16pt,[作者亲笔签名：],[导师亲笔签名：],[签字日期：　　年　月　日],[签字日期：　　年　月　日])
      sign();v(15mm);title([学位论文使用授权说明]);v(12pt)
      [本人完全了解浙江农林大学有关保留、使用学位论文的规定，即学校有权送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
      v(12pt)
      align(center,stack(dir:ttb,spacing:7pt,[延迟公开，在　　年公开后可适用本授权书。 □],[公　　开，本学位论文适用本授权书。　　 □],[（请在方框内打“√”）]))
      v(12mm);sign()
    })}
  }
  let folio(fmt)=context align(center,tx(counter(page).display(fmt),size:9pt))
  {
    set page(..paper,numbering:"I",header:none,footer:folio("I"))
    counter(page).update(1)
    if has("abstract"){
      title(meta.title);v(22pt);title([摘　要],s:15pt);v(22pt)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(22pt);[#tx([关键词：],size:14pt,font:ch,weight:"bold")#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:(amount:1em,all:true))
      if g("title_en")!=""{pad(x:2em,title(upper(g("title_en")),font:latin-serif));v(66pt)}
      title([ABSTRACT],s:15pt,font:latin-serif);v(44pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();v(44pt);[#strong[KEYWORDS: ]#lower(meta.keywords_en_list.join("; "))]}
    }
  }
  let hd(x)=if x.func()==[].func(){x.children}else{(x,)}
  if hd(s("body")).any(x=>x.func()==heading and x.depth==1){
    set page(..paper,header:none,footer:none,numbering:none)
    title([目　录]);v(44pt)
    show outline.entry:it=>{
      let d=it.element.at("depth",default:3)
      set text(size:if d==1{14pt}else{12pt},font:if d<=2{ch}else{cw})
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      it
    }
    outline(title:none,depth:4,indent:1.1em)
    if g("figure_lists",default:false)==true{
      pb();title([插图清单]);outline(title:none,target:figure.where(kind:image))
      pb();title([附表清单]);outline(title:none,target:figure.where(kind:table))
    }
  }
  // Section 3.2 requires the main text to open on a right page.
  pagebreak(to:"odd")
  let opener=metadata("text-start")
  let on-right()=calc.rem(here().page(),2)==1
  let hdr=context{
    let h=query(heading.where(level:1).before(here())).last(default:none)
    let on-page=query(heading.where(level:1)).find(x=>x.location().page()==here().page())
    let name=if on-page!=none{on-page.body}else if h!=none{h.body}else{[]}
    align(center,tx(if on-right(){name}else{[浙江农林大学#thesis]},size:9pt))
    v(2pt);line(length:100%,stroke:.35pt)
  }
  set page(..paper,header:hdr,numbering:"1",footer:folio("1"))
  counter(page).update(1)
  opener
  set heading(numbering:"1.1")
  show heading: h=>context{
    let d=h.depth
    if d==1{
      if counter(heading).at(h.location()).at(0,default:0)>1 and h.numbering!=none{pb()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let sz=(16pt,15pt,14pt,12pt).at(d - 1,default:12pt)
    let prefix=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:22pt - sz,spacing:22pt - sz,justify:false)
    block(sticky:true,width:100%,above:if d==1{0pt}else{8pt},below:if d==1{22pt}else{6pt},tx(prefix+h.body,size:sz,font:ch,weight:"bold"))
  }
  let by-chapter(n)={
    let h=query(heading.where(level:1).before(here())).last(default:none)
    if h==none{str(n)}
    else if h.body==[引言] or h.body==[绪论] or h.body==[结论]{h.body+str(n)}
    else{numbering("1.1",counter(heading).at(h.location()).at(0,default:1),n)}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:by-chapter)
  show figure.where(kind:table):set figure(supplement:[表],numbering:by-chapter)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show figure.caption:set text(size:10.5pt)
  show table.cell:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#by-chapter(n))])
  s("body")
  let start(t)={pb();heading(t,numbering:none)}
  if has("bibliography"){start([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:11.5pt,entry-spacing:11.5pt)}
  if has("appendix"){start([附录]);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  for (k,t) in (("index",[内容索引]),("biography",[作者简历]),("acknowledgements",[致谢])){
    if has(k) and (k=="index" or not blind){start(t);s(k)}
  }
  if g("back_cover_pdf")!="" and not blind{oni-embed-pdf-pages(g("back_cover_pdf"),pages:(1,))}
}
