#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let hide=meta.is_blind
  let priv(k)=if hide{""}else{g(k)}
  let names=if hide{()}else{meta.authors.map(x=>x.name)}
  let author=names.join("、")
  let degree=if g("doctor")==true{"博士"}else{"硕士"}
  let degree-en=if degree=="博士"{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let cover=[广州大学#(degree)学位论文]
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let kai=latin-serif.slice(0,-2)+zh-kai
  let spec=(paper:"a4",margin:25mm)
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let plain(x)=page(..spec,header:none,footer:none,numbering:none,x)
  let verso()=if g("two_sided")==true{plain([])}
  let cen(body,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text([#body],font:f,size:n,weight:w)
  })
  let rows(rs,w:53mm,ln:false)=block(inset:(left:15mm,right:12mm),{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(w,1fr),row-gutter:9pt,..rs.map(((k,v))=>([#k],if ln{
      block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),cen(v))
    }else{[#v]})).flatten())
  })
  let sub=if g("subtitle")==""{[]}else{[——#g("subtitle")]}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  plain({
    v(4mm);cen(cover,n:22pt,f:sans,w:"bold");v(12mm)
    cen(meta.title,n:22pt,f:sans,w:"bold")
    if sub!=[]{v(5pt);cen(sub,n:16pt,f:sans,w:"bold")}
    v(9mm);cen(g("title_en"),n:18pt,f:latin-serif,w:"bold")
    if not hide{
      v(18mm);cen(author,n:16pt,f:kai);v(12mm);cen([导师：#priv("advisor")],n:16pt,f:kai)
    }
    v(1fr);cen([广州大学],n:16pt,f:kai)
    v(5mm);cen(priv("completed"),n:15pt,f:kai);v(13mm)
  });verso()
  if not hide and g("signed_declaration")!=""{oni-embed-pdf-pages(g("signed_declaration"),pages:(1,))}
  else{plain({
    let sig(x)={set par(first-line-indent:0pt);[#x：#h(28mm)日期：　年　月　日]}
    cen([学位论文原创性声明],n:18pt,f:sans,w:"bold");v(16pt)
    [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
    v(16pt);sig("学位论文作者签名");v(30pt)
    cen([学位论文版权使用授权书],n:18pt,f:sans,w:"bold");v(16pt)
    [本学位论文作者完全了解广州大学有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属广州大学。学校有权保留并向国家主管部门或其指定机构送交论文的电子版和纸质版，允许学位论文被检索、查阅和借阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印、数字化或其他手段保存、汇编学位论文。（保密论文保密期满后，适用本声明）]
    parbreak();[本人电子文档的内容和纸质论文的内容相一致。本学位论文属于：]
    parbreak();[□ 保密，在#underline(h(2em))年解密后适用本授权书。]
    parbreak();[□ 不保密。]
    parbreak();[（请在以上相应方框内打“√”）]
    v(16pt);sig("学位论文作者签名");v(12pt);sig("导师签名")
  })};verso()
  let class-cn=(("分 类 号：",g("classification")),("密　　级：",g("secrecy")),("学校代码：","11078"),
    ("保密日期：",g("secrecy_date")),("学　　号：",priv("student_id")),("保密期限：",g("secrecy_duration")))
  let class-en=(("Classified Index:",g("classification")),("U.D.C.:",g("udc")),("School Number:","11078"),
    ("Secrecy Date:",g("secrecy_date")),("Student Number:",priv("student_id")),("Secrecy Period:",g("secrecy_duration")))
  let classes(cs)={set par(first-line-indent:0pt,justify:false)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:9pt,row-gutter:8pt,..cs.map(((k,v))=>([#k],[#v])).flatten())}
  if not hide and g("signed_titlepage")!=""{oni-embed-pdf-pages(g("signed_titlepage"),pages:(1,))}
  else{plain({
    classes(class-cn);v(20mm);cen(cover,n:22pt,f:sans,w:"bold");v(12mm)
    cen(meta.title,n:22pt,f:sans,w:"bold")
    if sub!=[]{v(4pt);cen(sub,n:16pt,f:sans,w:"bold")}
    v(11mm);cen(author,n:16pt,f:kai)
    v(17mm);rows((("学科专业（领域）：",g("field")),("研　究　方　向：",g("research")),("论文答辩日期：",priv("defend_date")),
      ("指导教师（签名）：",""),("答辩委员会主席（签名）：",""),("答辩委员会委员（签名）：",""),("",""),("",""),("","")),w:60mm,ln:true)
  })};verso()
  plain({
    set text(font:latin-serif,lang:"en")
    classes(class-en);v(20mm);cen([#degree-en of Guangzhou University],n:17pt,f:latin-serif,w:"bold");v(12mm)
    cen(g("title_en"),n:22pt,f:latin-serif,w:"bold")
    v(11mm);cen(priv("author_en"),n:16pt,f:latin-serif)
    v(17mm);rows((("Supervisor:",priv("advisor_en")),("Academic Degree Applied for:",g("degree_en")),
      ("Specialty:",g("field_en")),("Affiliation:",priv("institution_en")),("Date of Defence:",priv("defend_date_en")),
      ("Degree-Conferring-Institution:","Guangzhou University")),w:70mm)
  });verso()
  let chapter(..xs)={
    let q=xs.pos();let n=q.last()
    if q.len()==1{[第#(if g("han_numbering")==true{numbering("一",n)}else{n})章　]}
    else if q.len()==2 and g("han_numbering")==true{[第#numbering("一",n)节　]}
    else{numbering("1.1",..q)}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    let n=(18pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[ABSTRACT]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    align(if l==1{center}else{left},block(above:n/2,below:n/2,sticky:true,it))
  }
  let section(t,c)={new();heading(t,numbering:none);c}
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt)
  let label-for(loc)={
    let m=query(<gzhu-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:face,size:12pt)
    #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(label-for(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..spec,header:none,footer:foot("I"),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    section([摘　要],{
      v(12pt);slots.abstract
      if meta.keywords_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[#text([关键词：],font:sans,weight:"bold")#meta.keywords_list.join("；")]})}
    })
  }
  if "abstract-en" in slots{
    section([ABSTRACT],{
      set text(font:latin-serif,lang:"en")
      v(12pt);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]})}
    })
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    new();cen([目　录],n:18pt,f:sans,w:"bold");v(15pt)
    outline(title:none,depth:2,indent:2em)
  }
  new()
  set page(..spec,header:none,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)<gzhu-main>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,w:"bold")
        })})
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    for x in items{
      if is-chapter(x){
        new-chapter();restart();k+=1
        if app{
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A-1"}else{"1-1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A-1"}else{"1-1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))}
  if not hide and "publications" in slots{section([攻读#(degree)学位期间发表的学术论文],slots.publications)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(is-chapter)
    if k==none{spread(xs,app:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      spread(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),app:true)
    }
  }
  if not hide and "acknowledgements" in slots{section([后　记],slots.acknowledgements)}
}
