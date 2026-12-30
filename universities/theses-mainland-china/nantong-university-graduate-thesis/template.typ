#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let doctorate=get("doctoral")==true
  let degree=if doctorate{"博士"}else{"硕士"}
  let professional=get("professional")==true
  let group-name=if professional{"专业学位"}else{"学术学位"}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=(..latin-serif,..zh-serif)
  let dims=(paper:"a4",margin:(left:119.05pt,right:90.7pt,top:107.75pt,bottom:107.75pt))
  let nofolio=(..dims,header:none,footer:none,numbering:none)
  let new()=pagebreak(weak:true)
  let title(c,n:16pt,f:zh-sans,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    text(c,font:f,size:n,weight:w)
  }))
  let centered-n(c,n:16pt)=title(c,n:n,f:face,w:"regular")
  let block-heading(c)=block(width:100%,sticky:true,above:23pt,below:15pt,title(c,n:15pt))
  let seq(xs)=if xs.func()==[].func(){xs.children}else{(xs,)}
  let ch(x)=x.func()==heading and x.depth==1
  let indexes(xs)=xs.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let notation(..x)={let a=x.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
  set heading(numbering:notation)
  show heading:x=>{
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.8em)#x.body]}
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    if x.level==1{v(45.85pt);block-heading(head)}else{
      block(sticky:true,above:10pt,below:8pt,text(head,size:if x.level==2{14pt}else{12pt},font:if x.level==2{zh-sans}else{face},weight:"regular"))
    }
  }
  let sec(t)=heading(t,numbering:none)
  let anchor(t)=heading(t,numbering:none,supplement:[ntu-front])
  show heading.where(supplement:[ntu-front]):x=>box(width:0pt,height:0pt)
  let p(k)=if blind{""}else{get(k)}
  let fangs=zh-fangsong
  let cover-field(k,v,f:fangs)=grid(columns:(37mm,1fr),column-gutter:3mm,align:(left,top),
    text(k,font:f,size:14pt),block(width:100%,text(v,font:f,size:14pt)))
  let author=authors.join("、")
  let day=if get("date")==""{[年　月　日]}else{get("date")}
  let en=get("title_en")
  let schoolheader={
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    align(left,text([南通大学博硕士学位论文],size:10.5pt));v(5.25pt);line(length:100%,stroke:.55pt)
  }
  let header=if blind{none}else{schoolheader}
  let declaration(t,b,sig,space:62mm)=page(..nofolio,{
    place(top+left,dy:-16.65pt,line(length:100%,stroke:.55pt))
    anchor(t);v(space);title(t);v(64pt)
    set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
    par(b);v(13mm);sig
  })
  if not blind{
    if get("cover_pdf")!=""{oni-embed-pdf-pages(get("cover_pdf"),pages:(1,))}
    else{page(..nofolio,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      grid(columns:(1fr,1fr),text([中图分类号：#get("classification")],font:fangs,size:10.5pt),text([学校代码：10304],font:fangs,size:10.5pt))
      v(33mm);title([#group-name#degree 学位论文],n:28pt)
      v(23mm);title(meta.title,n:18pt,f:fangs)
      v(23mm)
      for q in (([申请人姓名：],if p("student_id")==""{author}else{[#author　学号：#p("student_id")]}),([指导教师：],p("advisor")),
        (if professional{[专业代码：]}else{[学科代码：]},get("major_code")),(if professional{[专业名称：]}else{[学科名称：]},get("major")),([论文研究方向：],get("research"))){
        block(width:100%,cover-field(..q),below:7pt)
      }
      v(1fr);title([论文完成日期　#day],n:14pt,f:fangs,w:"regular")
    })}
    declaration([南通大学学位论文原创性声明],
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。尽我所知，除文中已经注明引用的内容外，本学位论文的研究成果不包含任何其他个人或集体享有著作权的内容。对本论文所涉及的研究工作做出重要贡献的其他个人和集体，均已在论文中以明确的方式标明。本声明的法律结果由本人承担。],
      align(right,[学位论文作者签名：#h(13mm)\ 签名日期：#h(13mm)]),space:112.34mm)
    declaration([学位论文使用授权声明],
      [南通大学、教育主管部门、国家图书馆和教育部学位与研究生教育发展中心有权保留本人所送交学位论文的复印件和电子文档，可以采用影印缩印或其他复制手段保存论文，并通过网络向社会提供信息服务。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括刊登）论文的全部或部分内容。论文的公布（包括刊登）授权南通大学研究生院办理。],
      {align(left,[本学位论文属于：　保密　□　在　　年解密后，适用本授权书\ 　　　　　　　　不保密　□]);v(17mm);align(left,[学位论文作者签名：　　导师签名：]);v(33pt);align(left,[签名日期：　　　　　　签名日期：])},space:20mm)
  }
  page(..nofolio,{
    anchor([扉页]);v(32mm);title(meta.title,n:22pt)
    if en!=""{v(13mm);title(en,n:14pt,f:latin-serif)}
    v(24mm)
    for q in (([培 养 单 位：],p("college")),([申 请 学 位：],get("degree_name")),([学科或专业：],get("major")),([申请人姓名：],if p("student_id")==""{author}else{[#author　学号：#p("student_id")]}),
      ([指 导 教 师：],p("advisor")),([联合指导教师：],p("co_supervisor")),([论文完成日期：],day),([基 金 资 助：],p("funding"))){
      if not blind or (q.at(1)!="" and q.at(0) not in ([申请人姓名：],[论文完成日期：])){block(width:100%,cover-field(..q,f:face),below:8pt)}
    }
  })
  let reported(pos)=context{
    let starts=(query(<ntu-abstract>).at(0,default:none),query(<ntu-main>).at(0,default:none))
    if starts.at(1)!=none and pos.page()>=starts.at(1).location().page(){numbering("1",..counter(page).at(pos))}
    else if starts.first()!=none and pos.page()>=starts.first().location().page(){numbering("i",..counter(page).at(pos))}
  }
  let bs=seq(slots.body)
  if bs.any(ch){
    set page(..nofolio)
    title([目　录],n:15pt);v(13pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      let without=it.body() in ([南通大学学位论文原创性声明],[学位论文使用授权声明],[扉页])
      link(pos,it.indented(it.prefix(),if without{it.body()}else{[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#reported(pos)
      ]}))
    }
    set par(first-line-indent:0pt,leading:19.2pt,spacing:19.2pt,justify:false)
    outline(title:none,depth:3,indent:2em);new()
  }
  let folio(f)=context align(center,text(numbering(f,..counter(page).get()),font:latin-serif,size:10.5pt))
  if "abstract" in slots or "abstract-en" in slots{
    set page(..dims,header:header,header-ascent:10.9pt,footer:folio("i"),footer-descent:9.86pt,numbering:none)
    counter(page).update(1);[#metadata(none)<ntu-abstract>]
    if "abstract" in slots{
      anchor([摘要]);v(17pt);title(meta.title,n:16pt);v(10pt)
      if not blind{align(center,[研究生：#author　专业：#get("major")]);align(center,[指导教师：#p("advisor")])}
      v(35pt);title([摘　要],n:15pt);v(25pt);slots.abstract
      if meta.keywords_list.len()>0{v(10pt);block([#strong([关键词：])#meta.keywords_list.join("，")])};new()
    }
    if "abstract-en" in slots{
      anchor([Abstract]);v(17pt);set text(font:latin-serif,lang:"en",size:14pt,top-edge:1em,bottom-edge:0pt)
      set par(leading:6pt,spacing:6pt)
      if en!=""{title(en,n:18pt,f:latin-serif);v(10pt)}
      if not blind and p("author_en")!=""{align(center,text([POSTGRADUATE: #p("author_en")],size:10.5pt))}
      if not blind and p("advisor_en")!=""{align(center,text([SUPERVISOR: #p("advisor_en")],size:10.5pt))}
      title([Abstract],n:15pt,f:latin-serif);v(10pt);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(10pt);block([#strong([Keywords:]) #meta.keywords_en_list.join(", ")])};new()
    }
  }
  set page(..dims,header:header,header-ascent:10.9pt,footer:folio("1"),footer-descent:9.86pt,numbering:none)
  counter(page).update(1);[#metadata(none)<ntu-main>]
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
  show figure.where(kind:image):fig=>align(center,block(width:88%,fig))
  show figure.where(kind:table):fg=>context{
    let token=("nantong-table-start",fg.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    let nu=if fg.numbering!=none{numbering(fg.numbering,..counter(by(table)).at(fg.location()))}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.numbering!=none{centered-n([表 #nu（续）],n:10.5pt);v(4pt)}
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
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt,hanging-indent:2em)
  }
  for (key,label) in (("abbreviations",[英文缩写词表]),("literature-review",[综　述]),("review-bibliography",[综述参考文献])){
    let x=slots.at(key,default:none)
    if x!=none and x!=[]{new();sec(label);x}
  }
  let results=if blind{slots.at("publications-blind",default:none)}else{slots.at("publications",default:none)}
  if results!=none and results!=[]{new();sec([在攻读#degree 学位期间公开发表的论文与参加的项目]);results}
  if not blind and "acknowledgements" in slots{new();sec([致　谢]);slots.acknowledgements}
  if "appendix" in slots{
    let s=seq(slots.appendix);let ii=indexes(s)
    if ii.len()==0{new();sec([附录 A]);group(s,"A")}
    else{for (v,k) in ii.enumerate(){
      new();let n=numbering("A",v + 1)
      let intro=if v==0 and k>0{s.slice(0,k)}else{()}
      let anchor=intro.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      if anchored{anchor}
      tagged-h(s.at(k),sec([附录 #n#h(1em)#text(size:0pt)[ ]#s.at(k).body]))
      for q in (if anchored{intro.slice(0,-1)}else{intro}){q}
      counter(heading).update((v + 1,0))
      set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
      group(s.slice(k + 1,ii.at(v + 1,default:s.len())),n)
    }}
  }
}
