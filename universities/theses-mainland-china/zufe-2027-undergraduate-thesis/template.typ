#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let tx(c,size:12pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let school=[浙江财经大学]
  let paper=(paper:"a4",margin:(x:25mm,top:35mm,bottom:25mm))
  let pb()=pagebreak(weak:true)
  let plain(c)=page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    c
  })
  let private(k)=if blind{""}else{g(k)}
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
  plain({
    if not blind{align(right,image("school-mark.png",alt:"浙江财经大学校徽及校名",width:50mm))}
    v(17mm)
    align(center,tx([本　科　生　毕　业　论　文（设计）],size:26pt,weight:"bold"))
    v(23mm)
    align(center,block(inset:(x:5mm),tx([题目：#meta.title],size:18pt,font:ch,weight:"bold")))
    if g("subtitle")!=""{v(7mm);align(center,tx([——#g("subtitle")],size:16pt,font:zh-kai))}
    v(1fr)
    let row(a,b)=(tx(a,size:16pt),block(width:100%,stroke:(bottom:.6pt),inset:(bottom:4pt),align(center,tx(b,size:16pt))))
    align(center,block(width:118mm,grid(columns:(34mm,1fr),column-gutter:6mm,row-gutter:13pt,align:left+bottom,
      ..(([学生姓名：],name),([学　　号：],private("student_id")),([指导教师：],private("supervisor")),([所在学院：],private("college")),([专业名称：],g("major")),([班　　级：],private("class_name"))).map(((a,b))=>row(a,b)).flatten())))
    v(1fr)
    if g("date")!=""{align(center,tx(g("date"),size:14pt,font:ch,weight:"bold"))}
    v(13mm)
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{plain({
      v(8mm);align(center,tx([声明及论文使用的授权],font:ch,size:22pt,weight:"bold"));v(14mm)
      set text(size:15pt)
      set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明所呈交的论文是我个人在导师的指导下独立完成的。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写的研究成果。]
        v(16mm);align(center,[论文作者签名：　　　　　　　　年　　月　　日]);v(32mm)
        [本人同意浙江财经大学有关保留使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以上网公布全部内容，可以采用影印、缩印或其他复制手段保存论文。]
        v(16mm);align(center,[论文作者签名：　　　　　　　　年　　月　　日])
      }
    })}
  }
  let header=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,tx([#school#[]本科生毕业论文（设计）],size:9pt));v(2pt);line(length:100%,stroke:.4pt)
  })
  let folio(n)=context align(center,tx(counter(page).display(n),size:10.5pt))
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  set heading(numbering:"1.1")
  show heading: h=>context{
    let d=h.level;let size=(16pt,14pt,12pt).at(d - 1,default:12pt)
    let a=(32pt,20pt,17pt).at(d - 1,default:8pt)
    let b=(32pt,18pt,14pt).at(d - 1,default:8pt)
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.65em)]}
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    block(sticky:true,width:100%,above:a,below:b,align(if d==1{center}else{left},tx(p+h.body,size:size,font:ch,weight:"bold")))
  }
  let front-head(t)={
    show heading: h=>block(width:100%,below:0pt,sticky:true)
    heading(t,numbering:none)
  }
  {
    set page(..paper,header:header,header-ascent:5mm,numbering:"I",footer:folio("I"))
    counter(page).update(1)
    if has("abstract"){
      align(center,tx(meta.title,size:16pt,font:ch,weight:"bold"))
      if g("subtitle")!=""{v(4pt);align(center,tx([——#g("subtitle")],size:14pt,font:zh-kai))}
      v(24pt)
      front-head([摘　要])
      set text(font:zh-kai)
      [#tx([摘要：],font:ch,weight:"bold")#s("abstract")]
      if meta.keywords_list.len()>0{parbreak();[#tx([关键词：],font:ch,weight:"bold")#meta.keywords_list.join("；")]}
    }
    if has("abstract-en"){
      v(22pt)
      set text(font:latin-serif,lang:"en")
      if g("title_en")!=""{align(center,tx(g("title_en"),size:16pt,font:latin-serif,weight:"bold"))}
      if g("subtitle_en")!=""{v(4pt);align(center,tx([—#g("subtitle_en")],size:14pt,font:latin-serif))}
      v(18pt)
      front-head([Abstract])
      [#strong[Abstract: ]#s("abstract-en")]
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Key words: ]#meta.keywords_en_list.join("; ")]}
    }
    if node(s("body")).any(chapter){
      pb();align(center,tx([目　录],size:16pt,font:ch,weight:"bold"));v(19pt)
      show outline.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
      outline(title:none,depth:3,indent:1em)
    }
  }
  pb()
  set page(..paper,header:header,header-ascent:5mm,numbering:"1",footer:folio("1"))
  counter(page).update(1)
  show figure.caption:set text(font:zh-kai,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let part(c,app:false)={
    let a=node(c);let indices=a.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
    if indices.len()==0{c;return}
    let prefix=a.slice(0,indices.first())
    let intro=prefix
    if not app and prefix.len()>0{prefix.join()}
    for (i,j) in indices.enumerate(){
      pb()
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      let seq(k)=numbering(if app{"A.1"}else{"1.1"},i + 1,k)
      set figure(numbering:seq)
      set math.equation(numbering:k=>[(#seq(k))])
      let piece=a.slice(j,indices.at(i+1,default:a.len()))
      if app and i==0{((piece.first(),)+intro+piece.slice(1)).join()}else{piece.join()}
    }
  }
  let start(t)={pb();heading(t,numbering:none)}
  part(s("body"))
  if has("conclusion"){start([结　论]);s("conclusion")}
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
    start([参考文献]);render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt)
  }
  if has("appendix"){
    counter(heading).update(0)
    if node(s("appendix")).any(chapter){set heading(numbering:(..n)=>[附录 #numbering("A.1",..n.pos())]);part(s("appendix"),app:true)}
    else{start([附录]);s("appendix")}
  }
  if not blind and has("acknowledgements"){start([致　谢]);s("acknowledgements")}
}
