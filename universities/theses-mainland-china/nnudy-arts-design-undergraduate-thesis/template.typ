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
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let tx(c,size:12pt,font:cw,w:"regular")=text(c,size:size,font:font,weight:w)
  let title(c)=align(center,tx(c,size:16pt,font:ch,w:"bold"))
  let pb()=pagebreak(weak:true)
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))
  let hdr=align(center,tx([南京师范大学中北学院毕业论文（设计）],size:10.5pt))
  let folio(fmt)=context align(center,tx(counter(page).display(fmt),size:9pt))
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set document(title:meta.title,author:names)
  let cover()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    v(6mm);align(center,image("wordmark.jpg",alt:"南京师范大学中北学院校徽及中英文校名",width:153mm));v(16mm)
    align(center,tx([毕 业 论 文（设计）],size:22pt,font:ch,w:"bold"));v(16mm)
    align(center,tx(meta.title,size:22pt,font:ch,w:"bold"));v(23mm)
    let ruled(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:15pt)))
    align(center,block(width:91mm,grid(columns:(33mm,1fr),column-gutter:4mm,row-gutter:20pt,align:left+bottom,
      ..(([专　　　业：],g("major")),([学　　　号：],safe("student_id")),([作 者 姓 名：],names.join("、")),([指 导 教 师：],safe("supervisor")),
      ([职　　　称：],safe("supervisor_title")),([完 成 日 期：],g("date")))
      .map(((a,b))=>(tx(a,size:15pt),ruled(b))).flatten())))
    v(1fr);align(center,tx([教务处　制],size:14pt))
  }
  if g("wrap_cover",default:false){
    page(width:420mm,height:285mm,margin:(left:235mm,right:20mm,y:20mm),header:none,footer:none,cover())
  }else{
    page(..paper,header:none,footer:none,cover())
  }
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{page(..paper,header:none,footer:none,{
      v(20mm);title([毕业论文（设计）独创性声明及诚信承诺]);v(20mm)
      [作者郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下进行研究工作所取得的成果。尽我所知，除文中已经注明引用内容和致谢的地方外，本论文不包含其他个人或集体已经发表的研究成果，也不包含其他已申请学位或其他用途使用过的成果。]
      parbreak()
      [本人已被告知并明白，学院对毕业论文（设计）中的抄袭、剽窃、伪造、篡改、买卖、代写等学术不端行为将严肃处理，会导致毕业论文（设计）成绩不合格，无法正常毕业、取消学士学位资格或注销并追回已发放的毕业证书、学士学位证书等严重后果。]
      parbreak()
      [若在省教育厅、学院组织的毕业论文（设计）检查、评比中，被发现有抄袭、剽窃、弄虚作假等违反学术规范的行为，本人愿意接受按学院有关规定给予的处理，并承担相应责任。]
      v(34mm)
      set par(first-line-indent:0pt)
      [毕业论文（设计）题目：#meta.title]
      v(12pt);[作 者 签 名：　　　　　　　　　日期：　　　年　　月　　日]
    })}
  }
  set heading(numbering:(a,..b)=>{
    let x=b.pos()
    if x.len() < 4{numbering("1.1",a,..x)}else if x.len()==4{numbering("A.",x.last())}else{numbering("a.",x.last())}
  })
  show heading:h=>context{
    let d=h.depth
    let sz=(16pt,15pt,14pt,12pt).at(d - 1,default:12pt)
    let num=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    if d==1 and h.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    set par(first-line-indent:0pt,leading:sz*.5,spacing:sz*.5,justify:false)
    block(sticky:true,width:100%,above:6pt,below:6pt,align(if d==1{center}else{left},
      pad(left:if d<=2{0pt}else{2em},tx(num+h.body,size:sz,font:if d<=3{ch}else{cw},w:if d<=2{"bold"}else{"regular"}))))
  }
  {
    set page(..paper,header:hdr,header-ascent:7mm,numbering:"I",footer:folio("I"),footer-descent:10mm)
    counter(page).update(1)
    if has("abstract"){
      heading([摘　　要],numbering:none);v(19pt);s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(16pt);[#tx([关键词：],size:14pt,font:ch,w:"bold")#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      heading([Abstract],numbering:none);v(19pt);s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();v(16pt);[#tx([Key Words: ],size:14pt,font:ch,w:"bold")#meta.keywords_en_list.join("; ")]}
      pb()
    }
    let node(c)=if c.func()==[].func(){c.children}else{(c,)}
    if node(s("body")).any(x=>x.func()==heading and x.depth==1){
      heading([目　　录],numbering:none);v(13pt)
      show outline.entry:it=>{
        let one=it.element.depth==1
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        set text(font:if one{ch}else{cw},size:if one{14pt}else{12pt})
        it
      }
      outline(title:none,depth:3,indent:1.25em)
    }
  }
  pb()
  set page(..paper,header:hdr,header-ascent:7mm,numbering:"1",footer:folio("1"),footer-descent:10mm)
  counter(page).update(1)
  let fmt(n)={
    let a=counter(heading).get().first()
    numbering("1–1",if a < 1{1}else{a},n)
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:fmt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fmt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:ch,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(font:cw,size:10.5pt)
  set math.equation(numbering:n=>[(#fmt(n))])
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if slot-has-title{
      for it in slot-nodes{
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    }else{heading([绪论],numbering:none);s("introduction")}}
  s("body")
  if not blind and has("acknowledgements"){pb();heading([致　　谢],numbering:none);s("acknowledgements")}
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){pb();heading([参 考 文 献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)}
  if has("appendix"){pb();heading([附　　录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
