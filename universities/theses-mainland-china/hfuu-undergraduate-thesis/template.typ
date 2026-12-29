#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=zh-strong
  let kf=zh-kai
  let paper=(paper:"a4",margin:(x:31.8mm,y:25.4mm))
  let header=align(center,{text([合肥大学毕业设计（论文）],font:sf,size:9pt);v(4pt);line(length:100%,stroke:.6pt)})
  let footer=context align(center,text([第 #counter(page).display("1") 页],font:sf,size:9pt))
  let pb()=pagebreak(weak:true)
  let ctitle(c,size:16pt,font:hf)=align(center,text(c,font:font,size:size,weight:"bold"))
  let field(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),align(center,text(c,font:kf,size:16pt)))
  set document(title:meta.title,author:names)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(right,text([学校代码：#meta.at("school_code",default:"11059")],size:12pt))
    v(3mm);align(center,image("printed-wordmark.png",alt:"合肥大学中英文校名",width:103mm));v(6mm)
    ctitle([毕业设计（论文）],size:37pt);v(8pt)
    ctitle([BACHELOR DISSERTATION],size:24pt,font:latin-serif);v(1mm)
    align(center,image("printed-crest.png",alt:"合肥大学校徽",width:46mm));v(12mm)
    align(center,block(width:137mm,grid(columns:(31mm,1fr),column-gutter:2mm,row-gutter:9pt,align:left+bottom,
      text([课题名称],font:kf,size:16pt),field(meta.title),text([专　　业],font:kf,size:16pt),field(g("major")),
      text([姓　　名],font:kf,size:16pt),field(names.join("、")),text([学　　号],font:kf,size:16pt),field(safe("student_id")),
      text([指导教师],font:kf,size:16pt),field(safe("supervisor")),text([完成时间],font:kf,size:16pt),field(g("date")))))
  })
  if not meta.is_blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,2))}
    else{
      page(..paper,header:header,header-ascent:8mm,footer:none,{
        v(24mm);ctitle([合肥大学学位论文原创性声明],size:22pt);v(16mm)
        [郑重声明：本人所呈交的学位论文《#meta.title》是在导师的指导下，独立进行研究取得的成果。除文中已经注明引用的内容外，本论文不包含个人或集体已经发表或撰写过的作品成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果，并承诺因本声明而产生的法律结果由本人承担。]
        v(25mm);align(right,[学位论文作者：　　　　　　　　]);v(9pt);align(right,[日期：　　　年　　月　　日])
      })
      page(..paper,header:header,header-ascent:8mm,footer:none,{
        v(24mm);ctitle([合肥大学学位论文版权使用授权书],size:22pt);v(16mm)
        [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权合肥大学将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
        v(9pt);[本学位论文属于：];parbreak();[□ 保密，在　　　年解密后适用本授权书。];parbreak();[□ 不保密。]
        v(15mm);align(center,[学位论文作者签名：　　　　　　指导教师签名：　　　　　　]);v(7pt)
        align(center,[日期：　　年　　月　　日　　　日期：　　年　　月　　日])
      })
    }
  }
  set page(..paper,header:header,header-ascent:8mm,footer:none)
  counter(page).update(1)
  if has("abstract"){
    v(10mm);ctitle(meta.title);v(10pt);ctitle([中文摘要],size:14pt);v(11pt);s("abstract")
    if meta.keywords_list.len()>0{parbreak();[*关键词：*#meta.keywords_list.join("；")]}
    pb()
  }
  if has("abstract-en"){
    v(10mm);if g("title_en")!=""{ctitle(g("title_en"),font:latin-serif);v(10pt)};ctitle([Abstract],size:14pt,font:latin-serif);v(11pt)
    {set text(font:latin-serif);s("abstract-en")}
    if meta.keywords_en_list.len()>0{parbreak();[*Key words:* #meta.keywords_en_list.join("; ")]}
    pb()
  }
  set page(..paper,header:header,header-ascent:8mm,footer:footer,footer-descent:7mm)
  let num(..n)={
    let x=n.pos();let d=x.len();let a=x.last();let mode=meta.at("numbering_style",default:"chapter")
    if mode=="decimal"{numbering("1.1",..x)}
    else if mode=="mixed"{
      if d==1{[第#numbering("一",a)章]}else if d==2{[#numbering("一",a)、]}
      else if d==3{[（#numbering("一",a)）]}else{[#a.]}
    }else if mode=="chinese"{
      if d==1{[#numbering("一",a)、]}else if d==2{[（#numbering("一",a)）]}
      else if d==3{[#a、]}else if d==4{[（#a）]}else{numbering("1.1",..x)}
    }else if d==1{[第#numbering("一",a)章]}else{numbering(if d==2{"1."}else{"1.1"},..x.slice(1))}
  }
  set heading(numbering:num)
  let list(c)=if c in (none,[]){()}else if c.func()==[].func(){c.children}else{(c,)}
  if list(s("body")).any(e=>e.func()==heading and e.depth==1){
    ctitle([目　录],size:14pt);v(15pt)
    show outline.entry:set text(font:sf,size:10.5pt)
    show outline.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    outline(title:none,depth:3,indent:1em);pb()
  }
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    block(sticky:true,width:100%,above:12pt,below:8pt,align(if h.depth==1{center}else{left},
      text(p+h.body,font:if h.depth==1{hf}else{sf},size:if h.depth==1{15pt}else{14pt},weight:if h.depth==1{"bold"}else{"regular"})))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:sf,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  s("body")
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    pb();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
  if not meta.is_blind and has("acknowledgements"){pb();heading([致谢],numbering:none);s("acknowledgements")}
  if has("appendix"){pb();heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
