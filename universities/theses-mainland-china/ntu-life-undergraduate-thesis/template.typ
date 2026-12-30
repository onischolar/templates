#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let chem=false
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let dims=(paper:"a4",margin:(left:25mm,right:if chem{15mm}else{20mm},top:20mm,bottom:20mm))
  let nofolio=(..dims,header:none,footer:none,numbering:none)
  let new()=pagebreak(weak:true)
  let title(c,n:15pt,f:zh-sans,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    text(c,font:f,size:n,weight:w)
  }))
  let centered-n(c,n:16pt)=title(c,n:n,f:face,w:"regular")
  let block-heading(c)=block(width:100%,sticky:true,above:9pt,below:9pt,title(c))
  let seq(xs)=if xs.func()==[].func(){xs.children}else{(xs,)}
  let ch(x)=x.func()==heading and x.depth==1
  let indexes(xs)=xs.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let notation(..x)={let a=x.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true))
  set heading(numbering:notation)
  show heading:x=>{
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.8em)#x.body]}
    let n=if x.level==1{15pt}else if x.level==2{14pt}else{12pt}
    let blank=n/2
    set par(first-line-indent:0pt,justify:false,leading:blank,spacing:blank)
    let caption=text(head,font:if x.level==1{zh-sans}else{face},size:n,weight:"bold")
    block(sticky:true,width:100%,above:blank,below:blank,align(if x.level==1{center}else{left},caption))
  }
  let design=get("is_design")==true
  let noun=if design{"毕业设计"}else{"毕业论文"}
  let fill(v)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),{
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    text([#v],font:face,size:14pt)
  })
  let side(k,v)=grid(columns:(30mm,1fr),column-gutter:3mm,align:(left,bottom),text(k,font:zh-sans,weight:"bold",size:14pt),fill(v))
  let p(k)=if blind{""}else{get(k)}
  let sec(t)=heading(t,numbering:none)
  if p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else{page(..nofolio,{
      set par(spacing:0pt)
    set par(first-line-indent:0pt,justify:false)
    v(16mm)
    if chem{align(center,grid(columns:(28mm,70mm),column-gutter:8mm,align:center+horizon,image("ntu-cover-mark.jpeg",width:26mm),centered-n([南通大学],n:28pt)))}
    else{align(center,image("ntu-cover-mark.jpeg",width:101mm))}
    v(14mm);title([本科#noun],n:30pt)
    v(15mm)
    align(center,grid(columns:(12mm,113mm),stroke:.6pt,align:center+horizon,inset:8pt,
      [题#v(7pt)目],title(meta.title,n:18pt)))
    v(17mm)
    align(center,block(width:125mm,{
      for (k,v) in (("学生姓名：",authors.join("、")),("专　　业：",p("major")),("指导教师：",p("advisor")),("完成日期：",p("date"))){
        block(above:11pt,side(k,v))
      }
    }))
  })}
  if not blind{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{page(..nofolio,{
      set par(spacing:0pt)
      v(18mm);title(if chem{[原创性声明]}else{[诚信承诺书]});v(11mm)
      par([本人承诺：所呈交的#(if chem{[论文]}else{[#noun]})是本人在导师指导下进行的研究成果。除了文中特别加以标注和致谢的地方外，#(if chem{[论文中]}else{[其中]})不包含其他人已发表或撰写过的研究成果。参与同一工作的其他同志对本研究所做的任何贡献均已在文中作了明确的说明并表示了谢意。])
      v(16mm);align(center,[签　名：#h(24mm)日　期：#h(22mm)])
      v(13mm);title([本论文使用授权说明]);v(10mm)
      par([本人完全了解南通大学有关保留、使用学位论文的规定，即：学校有权保留论文及送交论文复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容。])
      par([（保密的论文在解密后应遵守此规定）])
      v(13mm);align(center,[学生签名：#h(14mm)指导教师签名：#h(14mm)日期：#h(12mm)])
    })}
  }
  if chem and not blind{
    page(..nofolio,{
      set par(spacing:0pt)
      v(28mm);title([南通大学],n:26pt);v(8mm);title([毕业设计（论文）],n:22pt)
      v(25mm);block([题目： #meta.title])
      v(24mm)
      for (k,v) in (("作　　者：",authors.join("、")),("专　　业：",p("major")),("班　　级：",p("class_name")),("指导教师：",p("advisor"))){block(above:8pt,side(k,v))}
      v(14mm);centered-n(if p("college")==""{[化学化工学院]}else{[#p("college")]});v(4mm);centered-n([#p("date")])
    })
  }
  let header=if blind{none}else{align(left,text(if chem{[南通大学毕业设计（论文）]}else{[南通大学#noun]},font:face,size:9pt))}
  let folio(f)=context align(center,text(numbering(f,..counter(page).get()),font:latin-serif,size:10.5pt))
  let front(t)=heading(t,numbering:none,supplement:[ntu-front])
  show heading.where(supplement:[ntu-front]):x=>box(width:0pt,height:0pt)
  let bs=seq(slots.body)
  let frontstyle=(..dims,header:header,header-ascent:4mm,footer:folio("I"),footer-descent:35%,numbering:none)
  set page(..frontstyle)
  counter(page).update(1)
  set text(size:12pt)
  if "abstract" in slots{
    front([摘　　要]);title([摘　　要]);v(8pt);slots.abstract
    if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#text([关键词：],weight:"bold",size:14pt)#meta.keywords_list.join("；")]})}
    new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    front([ABSTRACT]);title([ABSTRACT],f:latin-serif);v(8pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#text([Keywords:],weight:"bold",size:14pt) #meta.keywords_en_list.join("; ")]})}
    new()
  }
  if bs.any(ch){
    set page(..frontstyle,footer:if chem{folio("I")}else{none})
    if chem{front([目　　录])}
    title([目　　录]);v(if chem{9pt}else{16pt})
    show outline.entry:it=>{
      let pos=it.element.location()
      let main=query(<ntu-main>).at(0,default:none)
      let f=if main!=none and pos.page()>=main.location().page(){"1"}else{"I"}
      set text(font:if not chem and it.level==3{zh-kai}else{face},size:if not chem and it.level==1{14pt}else{12pt})
      link(pos,it.indented(it.prefix(),[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering(f,..counter(page).at(pos))
      ]))
    }
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    outline(title:none,depth:3,indent:if chem{2em}else{0pt})
    new()
  }
  set page(..dims,header:header,header-ascent:4mm,footer:folio("1"),footer-descent:35%,numbering:none)
  counter(page).update(1);[#metadata(none)<ntu-main>]
  set figure(gap:5pt)
  set figure.caption(separator:h(.45em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  let by(k)=figure.where(kind:k)
  show figure.where(kind:image):fig=>align(center,block(width:88%,fig))
  show figure.where(kind:table):fg=>context{
    let token=("ntu-life-table-start",fg.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    let nu=if fg.numbering!=none{numbering(fg.numbering,..counter(by(table)).at(fg.location()))}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.numbering!=none{align(right,text([续表 #nu],size:10.5pt));v(4pt)}
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.1pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.1pt))
      }else{it}
    }
    fg
  }
  let group(xs,prefix)={
    for k in (image,table){counter(by(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"."+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    for x in xs{x}
  }
  let indices=indexes(bs)
  if indices.len()==0{group(bs,"1")}
  else{
    for x in bs.slice(0,indices.first()){x}
    for (v,k) in indices.enumerate(){if v>0{new()};group(bs.slice(k,indices.at(v + 1,default:bs.len())),str(v + 1))}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt)
  }
  if not blind and "acknowledgements" in slots{new();sec([致　　谢]);slots.acknowledgements}
  if "appendix" in slots{
    let s=seq(slots.appendix);let ii=indexes(s)
    if ii.len()==0{new();sec([附录 A]);group(s,"A")}
    else{for (v,k) in ii.enumerate(){
      new();let n=numbering("A",v + 1)
      let intro=if v==0 and k>0{s.slice(0,k)}else{()}
      let anchor=intro.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      if anchored{anchor}
      keep-label(s.at(k),sec([附录 #n#h(1em)#text(size:0pt)[ ]#s.at(k).body]))
      for q in (if anchored{intro.slice(0,-1)}else{intro}){q}
      counter(heading).update((v + 1,0))
      set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
      group(s.slice(k + 1,ii.at(v + 1,default:s.len())),n)
    }}
  }
}
