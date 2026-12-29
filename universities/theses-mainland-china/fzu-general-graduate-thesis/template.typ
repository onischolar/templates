#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let deg=g("degree")
  let phd=deg in ("academic-doctor","engineering-doctor")
  let engineering=deg in ("engineering-master","engineering-doctor")
  let level=if phd{"博士"}else{"硕士"}
  let name=if blind{()}else{meta.authors.map(a=>a.name)}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let cw=(..latin-serif,..zh-serif)
  let ch=zh-strong
  let rr(c,size:12pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let center-title(c,size:18pt,font:ch)=align(center,rr(c,size:size,font:font,weight:"bold"))
  let paper=(paper:"a4",margin:(left:35mm,right:34mm,top:38mm,bottom:43mm))
  let plain(c)=page(paper:"a4",margin:(x:29mm,top:24mm,bottom:21mm),header:none,footer:none,numbering:none,{
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt);c
  })
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:name)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  plain({
    let dc(k)=if blind{""}else{g(k)}
    let small(t,v)=grid(columns:(1.35fr,1fr),column-gutter:1pt,rr(t,size:9pt),block(width:100%,stroke:(bottom:.3pt),inset:(bottom:1pt),rr(v,size:9pt)))
    grid(columns:(1fr,50mm,1fr),column-gutter:10pt,align:top,
      block({v(4mm);small([分类号],g("classification"));v(1mm);small([收藏编号],g("archive"));v(1mm);small([学校代码],[10386])}),
      align(center,image("university.jpg",alt:"福州大学校徽及校名",width:44mm)),
      block({v(4mm);small([学号],dc("student_id"));v(1mm);small([编号],dc("number"))}))
    v(3mm)
    center-title(if engineering{[工程类#level#[]专业学位研究生学位（毕业）论文]}else{[#level#[]研究生学位（毕业）论文]},size:if engineering{16pt}else{19pt},font:zh-kai)
    if engineering and not phd and g("engineering_type")!=""{v(4mm);align(center,rr([（#g("engineering_type")）],size:12pt,font:zh-kai))}
    v(17mm)
    block(width:100%,inset:(x:0mm),above:0pt,below:0pt,{
      set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
      align(center,rr(underline(meta.title),size:22pt,font:zh-kai))
    })
    v(1fr)
    let rows=(
      (if engineering{[专业学位类别／领域：]}else{[学　科　专　业：]},g("major")),
      ([研　究　方　向：],g("research")),
      ([研 究 生 姓 名：],name.join("、")),
      ([指导教师、职称：],dc("supervisor")),
      (if engineering{[行业导师、职称：]}else{[协助导师、职称：]},dc("co_supervisor")),
      ([所　在　学　院：],dc("college")),
      ([答辩委员会主席：],dc("chair")))
    grid(columns:(53mm,1fr),column-gutter:4pt,row-gutter:7pt,align:left+bottom,
      ..rows.map(((k,vv))=>(rr(k,size:14pt),block(width:100%,stroke:(bottom:.4pt),inset:(bottom:1pt),align(center,rr(vv,size:14pt))))).flatten())
    v(15mm)
    align(center,rr(if dc("date")==""{[二〇　　　年　　　月]}else{dc("date")},size:12pt))
    v(10mm)
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else if has("declaration"){plain(s("declaration"))}
    else{plain({
      let p(t,c)={center-title(t,size:14pt);v(8pt);par(first-line-indent:2em,justify:true,leading:6pt,spacing:6pt,c);v(12pt)}
      p([一　遵守学术行为规范承诺],[本人已熟知并愿意自觉遵守《福州大学研究生和导师学术行为规范实施办法》和《福州大学关于加强研究生毕业与学位论文质量管理的规定》的所有内容，承诺所提交的毕业和学位论文是终稿，不存在学术造假或学术不端行为，且论文的纸质版与电子版内容完全一致。])
      p([二　独创性声明],[本人声明所呈交的学位论文是本人在导师指导下独立进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人或其他集体已经发表或撰写过的研究成果，也不包含为获得福州大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。本人完全意识到本声明的法律结果由本人承担。])
      p([三　学位论文版权使用授权书],[按照国家有关保密规定，本学位论文不涉密。本学位论文作者完全了解国家有关保留、使用学位论文的法律、法规和学校有关规定，并同意以下事项：])
      [1、学校有权保留并向国家有关部门或机构送交本学位论文的复印件和相关电子储存介质，允许论文被查阅和借阅；]
      parbreak();[2、学校可以将本学位论文的全部或部分内容编入有关数据库进行信息技术服务，可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文，并用于学术活动。]
      parbreak();[本学位论文属于（必须在以下相应方框内打“√”，否则一律按“公开论文”处理）：]
      parbreak();[□ 暂不公开论文：由于本学位论文的部分研究成果处于申报知识产权保护期间，因此本学位论文申请暂不对外公开，将在二年后对外公开并按本授权书处理。]
      parbreak();[□ 公开论文：本学位论文可对外公开，并按本授权书处理。]
      v(14pt);[研究生本人签名：　　　　　　　签字日期：20　　 年　 月　 日]
      v(12pt);[研究生导师签名：　　　　　　　签字日期：20　　 年　 月　 日]
    })}
  }
  let footer(fmt)=context align(center,rr(counter(page).display(fmt),size:10.5pt))
  let hnum(..n)={let a=n.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  set heading(numbering:hnum)
  show heading: h=>context{
    let d=h.level
    let a=h.numbering==none
    let sz=(18pt,16pt,15pt,12pt).at(d - 1,default:12pt)
    let after=(33pt,21pt,13.5pt,7.5pt).at(d - 1,default:7.5pt)
    let ns=counter(heading).at(h.location())
    let prefix=if a{[]}else{[#(if h.numbering=="A.1" and d==1{[附录 ]}else{[]})#numbering(h.numbering,..ns)#box(width:1em)]}
    set par(justify:false,first-line-indent:0pt,leading:20pt - sz,spacing:20pt - sz)
    block(sticky:true,width:100%,above:if d==1{0pt}else{20pt - sz},below:after,align(if d==1{center}else{left},rr(prefix + h.body,size:sz,font:ch,weight:"bold")))
  }
  let tail(t,k,listed:true)={pb();heading(t,numbering:none,outlined:listed);s(k)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let body=nodes(s("body"))
  let has-toc=body.any(chapter)
  {
    set page(..paper,header:none,footer:footer("I"),footer-descent:10pt)
    counter(page).update(1)
    if has("abstract"){
      center-title(meta.title,size:18pt);v(12pt);center-title([中文摘要],size:14pt);v(12pt)
      s("abstract")
      if meta.keywords_list.len()>0 {v(12pt);rr([关键词：#meta.keywords_list.join("；")],font:ch,weight:"bold")}
      pb()
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      let en-header=latin-sans
      center-title(if g("title_en")==""{meta.title}else{g("title_en")},size:15pt,font:en-header)
      v(12pt);center-title([Abstract],size:14pt,font:en-header);v(12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);rr([Key words: #meta.keywords_en_list.join("; ")],font:en-header,weight:"bold")}
      pb()
    }
    if has-toc{
      center-title([目录]);v(16pt)
      show outline.entry:set text(size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:4,indent:1.6em)
    }
    if has("symbols"){tail([主要符号表],"symbols",listed:false)}
  }
  let header=context block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,rr(if calc.odd(counter(page).get().first()){meta.title}else{[福州大学#if engineering and not phd{[工程硕士]}else{level}#[]学位论文]},size:10.5pt))
    v(2pt);line(length:100%,stroke:.5pt)
  })
  set page(..paper,header:header,header-ascent:7pt,footer:footer("1"),footer-descent:10pt)
  counter(page).update(1)
  show figure: set block(above:20pt,below:20pt)
  show figure.caption:set text(font:cw,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set table(stroke:(x,y)=>if y==0{(top:.6pt,bottom:.4pt)}else{(bottom:.3pt)})
  show math.equation.where(block:true):set block(above:20pt,below:20pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let chapters(c,app:false)={
    let a=nodes(c);let starts=a.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
    if starts.len()==0{c;return}
    if starts.first()>0{a.slice(0,starts.first()).join()}
    for (i,j) in starts.enumerate(){
      pb()
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      let no(k)=if app{numbering("A-1",i+1,k)}else{numbering("1-1",i+1,k)}
      set figure(numbering:no)
      set math.equation(numbering:k=>[(#no(k))],number-align:right)
      let stop=starts.at(i+1,default:a.len())
      if not app and a.at(j).body==[结论]{heading([结论],numbering:none);a.slice(j+1,stop).join()}
      else{a.slice(j,stop).join()}
    }
  }
  chapters(s("body"))
  if has("conclusion"){let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pb();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { tail([结论],"conclusion") }}
  if not blind and has("acknowledgements"){tail([致谢],"acknowledgements")}
  if has("bibliography"){
    pb();heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:6.5pt,entry-spacing:9.5pt)
  }
  if has("appendix"){
    if not nodes(s("appendix")).any(chapter){pb();heading([附录],numbering:none)}
    counter(heading).update(0)
    set heading(numbering:"A.1")
    chapters(s("appendix"),app:true)
  }
  if not blind and has("author-bio"){tail([个人简历],"author-bio")}
  if not blind and has("publications"){tail([在学期间的研究成果及发表的学术论文],"publications")}
}
