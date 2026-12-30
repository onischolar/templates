#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let doctorate=get("doctoral")==true
  let degree=if doctorate{"博士"}else{"硕士"}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=(..latin-serif,..zh-serif)
  let dims=(paper:"a4",margin:(left:24mm,right:23mm,top:23mm,bottom:20mm))
  let nofolio=(..dims,header:none,footer:none,numbering:none)
  let new()=pagebreak(weak:true)
  let title(c,n:16pt,f:zh-sans,w:"bold")=align(center,block(width:100%,{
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
  set par(justify:true,leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true))
  set heading(numbering:notation)
  show heading:x=>{
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.8em)#x.body]}
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    if x.level==1{block-heading(head)}else{
      block(sticky:true,above:8pt,below:7pt,text(head,size:if x.level==2{15pt}else{14pt},font:if x.level==2{zh-sans}else{face},weight:"regular"))
    }
  }
  let sec(t)=heading(t,numbering:none)
  let p(k)=if blind{""}else{get(k)}
  let cover-field(k,v)=grid(columns:(29mm,1fr),column-gutter:3mm,align:(left,top),
    text(k,font:zh-sans,size:14pt),block(width:100%,text(v,size:14pt)))
  let jacket-art(file)=place(top+left,dx:-24mm,dy:-20mm,image(file,width:210mm,height:267.6mm))
  if not blind and get("print_jacket")==true{
    return page(width:440.06mm,height:297mm,margin:0mm,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      place(top+left,dy:2.9mm,image(if doctorate{"jacket-doctor.jpg"}else{"jacket-master.jpg"},width:440.06mm,height:267.6mm))
      place(top+left,dx:257mm,dy:32mm,block(width:47mm,{
        for row in (([分类号：],get("classification")),([学位代码：],get("degree_code")),([学校代码：],"10298"),([密级：],get("security")),([学号：],p("student_id"))){
          block(text([#row.first()#row.last()],size:10pt,font:zh-sans),below:3pt)
        }
        if doctorate{block(text([UDC：#get("udc")],size:10pt,font:zh-sans))}
      }))
      place(top+left,dx:245mm,dy:153mm,block(width:180mm,{
        title([#(degree+"学位论文")],n:29pt);v(16mm)
        align(center,block(width:146mm,{
          for q in (([论文题目：],meta.title),([作　者：],authors.join("、")),([专　业：],get("major")),([研究方向：],get("research")),([指导教师：],p("advisor"))){
            block(width:100%,cover-field(..q),below:6pt)
          }
        }))
      }))
      place(top+left,dx:208mm,dy:42mm,block(width:16mm,{
        let vertical(c)=align(center,box(width:12pt,text(c,size:10pt,font:zh-sans)))
        vertical(p("college"));v(13mm);vertical(p("student_id"));v(3mm);vertical(authors.join("、"))
        v(13mm);vertical(p("spine_year"));v(3mm);vertical(degree+"学位论文")
      }))
      place(bottom+left,dx:245mm,dy:-12mm,box(width:180mm,centered-n(get("date"),n:13pt)))
    })
  }
  if not blind and get("cover_pdf")!=""{oni-embed-pdf-pages(get("cover_pdf"),pages:(1,))}
  else{page(..nofolio,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if not blind{jacket-art(if doctorate{"school-doctor-front.jpg"}else{"school-front.jpg"})}
    v(if blind{5mm}else{7mm})
    for q in (([分 类 号],get("classification")),([学位代码],get("degree_code")),([学校代码],"10298"),([密　级],get("security")),([学　号],p("student_id"))){
      if q.at(1)!="" or not blind{block(width:100%,cover-field(..q),below:4pt)}
    }
    if doctorate{block(width:100%,cover-field([U D C],get("udc")),below:4pt)}
    v(if blind{44mm}else if doctorate{48mm}else{53mm});title([#(degree+"学位论文")],n:29pt);v(if blind{22mm}else{19mm})
    align(center,block(width:140mm,{
      for q in (([论文题目：],meta.title),([作　者：],authors.join("、")),([专　业：],get("major")),([研究方向：],get("research")),([指导教师：],p("advisor"))){
        if not blind or q.at(0) not in ([作　者：],[指导教师：]){block(width:100%,cover-field(..q),below:7pt)}
      }
    }))
    v(1fr);centered-n(if get("date")==""{[二〇　年　月]}else{get("date")},n:14pt);v(3mm)
  })}
  if not blind{
    if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
    else{page(..nofolio,{
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
      title([学位论文原创性声明]);v(12pt)
      par([本人郑重声明：所呈交的学位论文，是本人在导师的指导下进行的研究工作所取得的成果。尽我所知，除文中已经特别注明引用的内容和致谢的地方外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式注明并表示感谢。本人完全意识到本声明的法律结果由本人承担。])
      v(12pt);align(left,[学位论文作者（本人签名）：#h(32mm) 年　月　日]);v(23pt)
      title([学位论文出版授权书]);v(11pt)
      par([本人及导师完全同意《中国博士学位论文全文数据库出版章程》、《中国优秀硕士学位论文全文数据库出版章程》（以下简称“章程”，见 www.cnki.net），愿意将本人的学位论文提交“中国学术期刊（光盘版）电子杂志社”在《中国博士学位论文全文数据库》、《中国优秀硕士学位论文全文数据库》中全文发表和以电子、网络形式公开出版，并同意编入 CNKI《中国知识资源总库》，在《中国博硕士学位论文评价数据库》中使用和在互联网上传播，同意按“章程”规定享受相关权益。])
      v(8pt);align(left,[论文密级：\ □公开　□保密（　　 年　月至　　 年　月）（保密的学位论文在解密后应遵守此协议）\ 作者签名：\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_　　　导师签名：\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\ 　　年　月　日　　　　　　　　　　年　月　日])
      v(17pt);title([稿酬领取通知],n:14pt);v(5pt)
      set text(size:10.5pt);set par(leading:4pt,spacing:4pt)
      par([学位论文出版后，杂志社向被录用论文作者支付稿酬，稿酬支付标准为博士论文作者一次性获得价值 400 元人民币的“CNKI 网络数据库通用检索阅读卡”和 100 元人民币的现金稿酬；硕士论文作者一次性获得价值 300 元人民币的“CNKI 网络数据库通用检索阅读卡”和 60 元人民币现金稿酬。请作者直接与杂志社联系领取学位论文发表证书和稿酬。])
      par([联系人：李老师；王老师　E-mail：degreetax\@cnki.net\ 电话：010－62791817（兼传真）、62791814（兼传真）、62790305\ 通讯地址：北京清华大学邮局 84-48 信箱 通用（国内）资源合作中心 学位论文部，邮编：100084])
    })}
    if "acknowledgements" in slots{page(..nofolio,{
      title([致　谢]);v(10pt);set text(font:zh-kai,size:12pt);slots.acknowledgements
      if authors.len()>0{v(10pt);align(right,par([作者：#authors.join("、")]))}
      if p("ack_date")!=""{v(5pt);align(right,par(p("ack_date")))}
    })}
  }
  if blind and doctorate{page(..nofolio,{
    title([博士学位论文自评表]);v(14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    block([作者自述博士学位论文的主要创新点：]);if get("blind_innovation")!=""{par(get("blind_innovation"))};v(17mm)
    title([博士学位论文研究成果的发表或获奖情况（第一作者署名南京林业大学）],n:12pt);v(7pt)
    let rows=get("blind_results").split("
").filter(x=>x!="")
    let fields=([序号],[发表论文题目／获奖成果名称],[刊物名称／授奖部门],[发表时间／期刊号、页码],[获奖的时间、等级],[对应博士学位论文章节],[备注])
    table(columns:(.6fr,1.5fr,1.1fr,1.35fr,1.25fr,1.1fr,.7fr),align:center+horizon,stroke:.55pt,
      inset:4pt,table.header(..fields),..(if rows.len()==0{(..range(7).map(x=>[]),)}else{
        rows.map(x=>{let cells=x.split("|");range(7).map(j=>cells.at(j,default:""))}).flatten()
      }))
    v(16mm);block([作者对博士学位论文不足之处的自我评述：])
    if get("blind_limitations")!=""{par(get("blind_limitations"))}
  })}
  let folio(f)=context align(center,text(numbering(f,..counter(page).get()),font:latin-serif,size:10.5pt))
  let rawhead(t)=title(t)
  if "abstract" in slots or "abstract-en" in slots{
    set page(..dims,header:none,footer:folio("i"),footer-descent:35%,numbering:none)
    counter(page).update(1)
    if "abstract" in slots{
      rawhead([摘　要]);v(10pt);slots.abstract
      if meta.keywords_list.len()>0{v(12pt);block([#strong([关键词：])#meta.keywords_list.join("；")])}
      new()
    }
    if "abstract-en" in slots{
      set text(font:latin-serif,lang:"en")
      if get("title_en")!=""{title(get("title_en"),f:latin-serif,w:"regular");v(5pt)}
      title([Abstract],f:latin-serif,w:"regular");v(9pt);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);block([#strong([Keywords:]) #meta.keywords_en_list.join("; ")])}
      new()
    }
  }
  let bs=seq(slots.body)
  if bs.any(ch){
    set page(..dims,header:none,footer:folio("I"),footer-descent:35%,numbering:none)
    counter(page).update(1)
    rawhead([目　录]);v(10pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      link(pos,it.indented(it.prefix(),[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering("1",..counter(page).at(pos))
      ]))
    }
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    outline(title:none,depth:3,indent:2em)
    new()
  }
  set page(..dims,header:none,footer:folio("1"),footer-descent:35%,numbering:none)
  set par(justify:true,leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true))
  counter(page).update(1)
  set figure(gap:5pt)
  set figure.caption(separator:h(.45em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:zh-sans,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  let by(k)=figure.where(kind:k)
  let fig-no(k,f)=if f.numbering==none{""}else{numbering(f.numbering,..counter(by(k)).at(f.location()))}
  let translated(f,txt,pre)=context if f.numbering!=none and txt!=[]{
    if f.kind==table{[#metadata((loc:f.location(),title:txt))<njfu-tab-en>]}
    align(center,block({
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      text([#pre#fig-no(f.kind,f)#h(.5em)#txt],font:latin-serif,size:10.5pt)
    }))
  }
  show figure.where(kind:image):f=>context{
    show block.where(above:.35em):q=>if q.body.func()==align{q}else{translated(f,q.body,"Fig. ")}
    show grid:q=>{show block.where(above:.35em):child=>block(above:4pt,child.body);q}
    f
  }
  show figure.where(kind:table):fg=>context{
    let token=("njfu-table-start",fg.location())
    let nu=fig-no(table,fg)
    let extra=if fg.body.func()==[].func(){fg.body.children.last(default:[])}else{[]}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,{
      metadata(token);c
      show block.where(above:.35em):q=>if q.body.func()!=align{translated(fg,q.body,"Tab. ")}
      extra
    })
    show block.where(above:.35em):q=>if q.body.func()==align{q}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.numbering!=none{centered-n([表 #nu（续）],n:10.5pt)
          let e=query(<njfu-tab-en>).find(x=>x.value.loc==fg.location())
          if e!=none{align(center,text([Tab. #nu #e.value.title (continued)],font:latin-serif,size:10.5pt))};v(4pt)}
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
    let n(i)=prefix+"-"+str(i)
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
  let results=if blind{slots.at("publications-blind",default:none)}else{slots.at("publications",default:none)}
  if results!=none and results!=[]{new();sec([攻读学位期间发表的学术论文]);results}
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:2em)
  }
  if "appendix" in slots{
    let s=seq(slots.appendix);let ii=indexes(s)
    if ii.len()==0{new();sec([附录 A]);group(s,"A")}
    else{for (v,k) in ii.enumerate(){
      new();let n=numbering("A",v + 1)
      let intro=if v==0 and k>0{s.slice(0,k)}else{()}
      let anchor=intro.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      if anchored{anchor}
      rehead(s.at(k),[附录 #n#h(1em)#text(size:0pt)[ ]#s.at(k).body])
      for q in (if anchored{intro.slice(0,-1)}else{intro}){q}
      counter(heading).update((v + 1,0))
      set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
      group(s.slice(k + 1,ii.at(v + 1,default:s.len())),n)
    }}
  }
  if not blind{page(..nofolio,jacket-art("school-back.jpg"))}
}
