#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let released(k)=if meta.is_blind{""}else{g(k)}
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let names=authors.join("、")
  let doctoral=g("doctoral")==true and g("new_form")!=true
  let degree=if doctoral{"博士"}else{"硕士"}
  let eq=doctoral and g("equivalency")==true
  let novel=not doctoral and g("new_form")==true
  let professional=not doctoral and (novel or g("professional")==true)
  let category=g("degree_category")
  let kind=if professional{category+"硕士专业学位"}else{category+degree+"学位"}
  let face=zh-serif+latin-serif
  let en=latin-serif+zh-serif
  let sans=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(x:32mm,y:35mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let cen(c,s:18pt,font:sans,w:"regular")=align(center,block({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text(c,font:font,size:s,weight:w)
  }))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let under(c)=block(width:100%,stroke:(bottom:.45pt),inset:(top:1pt,bottom:2pt),
    align(center,block({set par(first-line-indent:0pt,leading:4pt,justify:false);c})))
  let form(k,v,width:27mm)=grid(columns:(width,1fr),column-gutter:3pt,align:left+horizon,k,under(v))
  let form-pair(a,b,c,d,w:28mm,w2:28mm)=grid(columns:(1fr,1fr),column-gutter:8pt,form(a,b,width:w),form(c,d,width:w2))
  let supervisor(who,key)=grid(columns:(28mm,1fr),column-gutter:4pt,align:left+horizon,who,stack(dir:ttb,spacing:3pt,
    grid(columns:(1fr,1fr,1fr),column-gutter:5pt,form([姓名],released(key),width:10mm),
      form([职称],released(key+"_title"),width:10mm),form([学位],released(key+"_degree"),width:10mm)),
    form-pair([单位],released(key+"_unit"),[邮编],released(key+"_zip"),w:10mm,w2:10mm)))
  let badge()=align(center,image("whut-wordmark.png",width:111.4mm))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    if novel{v(9pt);cen([专业学位研究生新形式硕士学位论文],s:14pt);v(17pt)}
    else{v(43.9pt)}
    badge()
    v(if novel{26pt}else{10.2pt})
    cen("（申请"+(if eq{"同等学力　"}else{""})+kind+"论文）",s:14pt,font:face)
    v(22mm)
    cen(meta.title,s:26pt,w:"bold")
    if novel and g("thesis_form")!=""{v(5pt);cen([（#g("thesis_form")）],s:16pt)}
    v(.9fr)
    let dept=if professional{(("专业学位类别：",category),("专业领域：",g("field")))}else{(("学科专业：",g("major")),)}
    let advisor=if professional{(("副指导教师：",released("coadvisor")),)}else{()}
    let vals=(("培养单位：",released("school")),)+dept+(("论文作者：",names),("指导教师：",released("advisor")))+advisor
    align(center,block(width:124mm,{
      set text(font:face,size:16pt)
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      stack(dir:ttb,spacing:8pt,..vals.map(((k,v))=>form(k,v,width:40mm)))
    }))
    v(.9fr)
    cen(g("cover_date"),s:16pt,font:face);v(9mm)
  })
  leaf({
    set text(font:face,size:12pt)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    form-pair([分类号],g("classification"),[密　级],g("security"),w:18mm,w2:18mm)
    v(4pt);form-pair([UDC],g("udc"),[学校代码],[10497],w:18mm,w2:18mm)
    v(12pt);badge();v(8pt);cen([学　位　论　文],s:26pt,font:sans)
    v(10pt)
    stack(dir:ttb,spacing:5pt,
      form([题　目],meta.title),form([英文题目],g("title_en")),form([论文作者],names),
      supervisor([指导教师],"advisor"),supervisor([副指导教师],"coadvisor"),
      form-pair([申请学位级别],degree,[学科专业名称],g("major")),
      form-pair([论文提交日期],g("submit_date"),[论文答辩日期],released("defense_date")),
      form-pair([学位授予单位],[武汉理工大学],[学位授予日期],released("award_date")),
      form-pair([答辩委员会主席],released("chair"),[评　阅　人],released("reviewers"),w:34mm),
      form([答辩委员会委员],released("committee"),width:35mm))
    v(12pt);cen(g("cover_date"),s:14pt,font:face)
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else if not blind{leaf({
    set text(font:face,size:14pt)
    set par(first-line-indent:(amount:2em,all:true),leading:14pt)
    v(5pt);cen([研究生学位论文的独创性声明]);v(12pt)
    par([本人声明，所呈交的论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得武汉理工大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。])
    par([签　名：　　　　　　　　　日　期：]);v(43pt)
    cen([学位论文使用授权书]);v(12pt)
    par([本人完全了解武汉理工大学有关保留、使用学位论文的规定，即学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权武汉理工大学可以将本学位论文的全部内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存或汇编本学位论文。同时授权经武汉理工大学认可的国家有关机构或论文数据库使用或收录本学位论文，并向社会公众提供信息服务。])
    par([（保密的论文在解密后应遵守此规定）]);v(10pt)
    par([研究生（签名）：　　　导 师（签名）：　　　日 期：])
  })}
  let pref(..ys)={
    let x=ys.pos()
    if x.len()==1{[第#numbering("一",x.first())章#h(1em)]}else{numbering("1.1",..x)}
  }
  set heading(numbering:pref)
  show heading:it=>{
    let n=it.level
    set text(font:sans,size:(18pt,16pt,14pt,12pt).at(n - 1,default:12pt))
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    if n==1{v(8pt)}
    align(if n==1{center}else{left},block(above:if n==1{0pt}else{10pt},below:12pt,sticky:true,it))
  }
  show heading.where(supplement:[WHUT Abstract]):it=>box(width:0pt,height:0pt)
  let front=t=>heading(t,numbering:none,supplement:[WHUT Abstract])
  let section(t,c,visible:true)={new();heading(t,numbering:none,outlined:visible);c}
  let folio(n)=context cen(counter(page).display(n),s:10.5pt,font:latin-serif)
  let running=if novel{"武汉理工大学专业学位研究生新形式硕士学位论文"}else{"武汉理工大学"+degree+"学位论文"}
  let running-head={
    let label=cen(running,s:10.5pt,font:face)
    label
    v(4.5pt);line(length:100%,stroke:.5pt)
  }
  let phase(loc)={
    let p=query(<whut-main>).at(0,default:none)
    if p!=none and loc.page()>=p.location().page(){"1"}else{"I"}
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:18.35pt,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    front([中文摘要]);v(13.5pt);cen([摘要],s:15pt);v(21.4pt)
    slots.abstract
    if meta.keywords_list.len()>0{par(first-line-indent:0pt,[*关键词：*#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    set text(font:en,lang:"en")
    front([Abstract]);v(18.4pt);cen([Abstract],s:15pt,font:en,w:"bold");v(26.3pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{par(first-line-indent:0pt,[*Key words:* #meta.keywords_en_list.join("; ")])}
    new()
  }
  if body.any(root){
    show outline.entry:it=>{
      let font=if it.element.level==1{latin-serif.slice(0,-2)+zh-sans}else{face}
      link(it.element.location(),it.indented(text(it.prefix(),font:font),[
        #set text(font:font,size:12pt)
        #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(phase(it.element.location()),..counter(page).at(it.element.location()))
      ]))
    }
    v(10pt);heading([目录],numbering:none,outlined:false);outline(title:none,depth:3,indent:2em)
  }
  new()
  set page(header:running-head,header-ascent:5.5pt,footer:folio("1"))
  counter(page).update(1);[#metadata(none)<whut-main>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        table(columns:(1fr,)*n,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set math.equation(supplement:[式],number-align:right)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sequence(xs,appendix:false)={
    let n=0
    for x in xs{
      if root(x){
        new();n+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if appendix{
          let h=heading([附录 #numbering("A",n)#h(.5em)#text(size:0pt)[ ]#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let k=if appendix{numbering("A",calc.max(1,n))}else{str(calc.max(1,n))}
        set heading(numbering:if appendix{(..v)=>numbering("A.1",..v.pos())}else{pref})
        set figure(numbering:i=>k+"-"+str(i))
        set math.equation(numbering:i=>"("+k+"-"+str(i)+")")
        x
      }
    }
  }
  sequence(body)
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if not blind and "publications" in slots{section([科研成果目录],slots.publications)}
  if "appendix" in slots{
    let x=nodes(slots.appendix)
    let k=x.position(root)
    if k==none{section([附录],slots.appendix)}else{
      let last=x.slice(0,k).enumerate().filter(((_,e))=>e not in ([],[ ]) and e.func()!=parbreak).map(e=>e.first()).last(default:none)
      let at=if last!=none and x.at(last).func()==(context []).func(){last}else{k}
      sequence(x.slice(at,k)+(x.at(k),)+x.slice(0,at)+x.slice(k+1),appendix:true)
    }
  }
  if not blind and g("spine")==true{
    page(width:25mm,height:297mm,margin:(x:2mm,y:55mm),header:none,footer:none,numbering:none,{
      let vert(v,budget)={
        let chars=str(v).clusters()
        let maxrows=int(calc.floor(budget/12pt))
        let chunks=range(0,chars.len(),step:maxrows).map(j=>chars.slice(j,calc.min(j+maxrows,chars.len())))
        block(height:budget,width:100%,align(center+horizon,grid(
          columns:(1fr,)*calc.max(1,chunks.len()),column-gutter:2pt,
          ..chunks.map(part=>grid(columns:(1fr,),rows:(12pt,)*part.len(),
            ..part.map(c=>align(center+horizon,text(c,size:10pt,font:face))))))))
      }
      vert(meta.title,288pt);v(5pt);vert(names,137pt);v(5pt);vert("武汉理工大学",72pt)
    })
  }
}
