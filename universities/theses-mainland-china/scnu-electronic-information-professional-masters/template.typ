#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let author=if blind{()}else{meta.authors.map(a=>a.name)}
  let degree="硕士"; let degree-en="Master"
  let study=if ("港澳台生","留学生").contains(g("student_route")){[ #g("student_route")]}else{[]}
  let face=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:25mm)
  let new()=pagebreak(weak:true)
  let blank(c)=page(..sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);c})
  let line(c,size:18pt,font:sans,weight:"bold",below:12pt)=align(center,block(sticky:true,below:below,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(c,font:font,size:size,weight:weight)
  }))
  let gap()={
    let pg=here().page()
    let ends=query(<scnu-before-recto>).map(x=>x.location().page())
    let starts=query(<scnu-after-recto>).map(x=>x.location().page())
    ends.zip(starts).any(((a,b))=>a < pg and pg < b)
  }
  let folio()=context if not gap(){align(center,text(counter(page).display(page.numbering),size:10.5pt,font:latin-serif))}
  let rows(vals,width:120mm)=align(center,block(width:width,{
    set text(font:face,size:14pt)
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(43mm,1fr),column-gutter:6pt,row-gutter:10pt,align:left+horizon,
      ..vals.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,v)))).flatten())
  }))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  show:oni-academic-defaults
  set document(title:meta.title,author:author)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  blank({
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:5pt,
      [分类号：],align(right,[密级：#if not blind {if g("secrecy")=="" { [公开] } else {g("secrecy")}}]),
      [UDC：],align(right,[学号：#if not blind{g("student_id")}]))
    v(12mm)
    align(center,image("assets/scnu-mark.png",width:116mm))
    line([South China Normal University],font:latin-serif,size:15pt)
    v(8mm)
    line([#degree 学位论文],size:26pt)
    line([（专业学位#study）],size:16pt)
    v(5mm)
    let glyphs=meta.title.clusters()
    let han=glyphs.filter(x=>x >= "一" and x <= "龿").len()
    let title-width=if glyphs.len()>20 and han*2>=glyphs.len(){
      calc.min(160mm,(calc.ceil(glyphs.len()/calc.ceil(glyphs.len()/20))+1)*22pt)
    }else{160mm}
    align(center,block(width:140mm,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,block(width:calc.min(140mm,title-width),line(meta.title,size:22pt,below:0pt)))))
    v(1fr)
    rows((("学 位 申 请 人：",author.join("、")),("学　科　专　业：",g("major")),
      ("论 文 研 究 方 向：",g("direction")),("所　在　学　院：",g("school")),
      ("导师姓名及职称：",if blind{""}else{g("advisor")}),
      ("校外（行业）导师：",if blind{""}else{g("industry_advisor")})))
    v(12mm)
    line(g("completed"),font:face,size:14pt,weight:"regular")
    v(9mm)
  })
  blank({
    set text(font:latin-serif,size:14pt,lang:"en")
    v(25mm)
    line([South China Normal University],size:19pt,font:latin-serif)
    v(10mm)
    line([A Dissertation Submitted for the Degree of #degree-en],size:16pt,font:latin-serif)
    v(12mm)
    line(g("title_en"),size:22pt,font:latin-serif)
    v(1fr)
    rows((("Supervisor: ",if blind{""}else{(g("advisor_en"),g("industry_advisor_en")).filter(x=>x!="").join("; ")}),
      ("Candidate: ",if blind{""}else{g("candidate_en")}),
      ("Major: ",g("major_en")),("Research direction: ",g("direction_en")),("Department/School: ",g("school_en"))))
    v(13mm)
    line(g("completed_en"),size:16pt,font:latin-serif)
  })
  if not blind{
    if g("defense_pdf")!=""{oni-embed-pdf-pages(g("defense_pdf"),pages:(1,))}
    else{blank({
      line([华南师范大学学位答辩合格证明])
      par([学位申请人 #author.join("、") 向本#degree 学位答辩委员会提交题为 #text(meta.title,weight:"bold") 的#degree 学位论文，经答辩委员会表决，本学位论文答辩合格，特此证明。])
      v(14pt);line([#degree 学位论文答辩委员会成员名单],size:14pt)
      table(columns:(1fr,1fr,2fr,1fr),align:center,inset:7pt,[姓名],[职称],[单位],[备注],..range(24).map(_=>[ ]))
      v(22pt);align(right,block(width:82mm,[
        指导老师（签名）：#linebreak()#v(8pt)华南师范大学 #g("school")（公章）#linebreak()#v(8pt)年　　月　　日
      ]))
    })}
  }
  let adj(mark,body,en-slot:false)={
    let ff=if en-slot{latin-serif}else{face}
    set text(font:ff,lang:if en-slot{"en"}else{"zh"})
    line(mark,font:if en-slot{latin-serif}else{sans})
    body
    let keys=if en-slot{meta.keywords_en_list}else{meta.keywords_list}
    if keys.len()>0{
      v(12pt)
      par(first-line-indent:0pt,[#text(if en-slot{[Keywords: ]}else{[关键词：]},font:if en-slot{latin-serif}else{sans},weight:"bold")#keys.join(if en-slot{"; "}else{"；"})])
    }
  }
  set page(..sheet,numbering:"I",header:none,footer:folio(),footer-descent:10mm)
  counter(page).update(1)
  if "abstract" in slots{adj([摘　要],slots.abstract);new()}
  if "abstract-en" in slots{adj([ABSTRACT],slots.at("abstract-en"),en-slot:true);new()}
  set heading(numbering:"1.1")
  show heading:it=>context{
    let n=it.level
    let sz=(18pt,15pt,14pt,12pt).at(n - 1,default:12pt)
    set text(font:sans,size:sz,weight:"bold")
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let ntext=if it.numbering==none{[]}else{
      [#text(numbering(it.numbering,..counter(heading).at(it.location())),font:latin-serif)#h(1em)]
    }
    align(if n==1{center}else{left},block(sticky:true,above:10pt,below:9pt,ntext + it.body))
  }
  line([目　录])
  let toc(c)={
    show outline.entry:it=>link(it.element.location(),{
      set par(first-line-indent:0pt,leading:6pt)
      set text(font:face,size:12pt)
      it.prefix();it.body();h(.35em);box(width:1fr,it.fill);h(.35em);it.page()
    })
    c
  }
  toc(outline(title:none,depth:3))
  let item-id(key,loc)={
    let app=counter("scnu-app").at(loc).first()
    let n=counter(key).at(loc).first()
    if app>0{numbering("A.1",app,n)}
    else{numbering("1.1",counter(heading).at(loc).at(0,default:1),n)}
  }
  context{
    for (selector,title,prefix) in ((figure.where(kind:image),[图清单],[图]),(figure.where(kind:table),[表清单],[表])){
      let all=query(selector).filter(f=>f.has("caption") and f.caption!=none)
      if all.len()>=3{
        new();line(title)
        for f in all{
          let loc=f.location()
          let folio=counter(page).at(loc).first()
          link(loc,par(first-line-indent:0pt,[
            #prefix #item-id(selector,loc)#h(1em)#f.caption.body#h(.3em)#box(width:1fr,repeat[.])#h(.3em)#folio
          ]))
        }
      }
    }
  }
  let body=();let symbols=(); let collecting=false
  for obj in nodes(slots.body){
    if obj.func()==heading and obj.depth==1{
      collecting=("主要符号表","主要符号说明","主要符号说明表").contains(plain(obj.body))
      if not collecting{body.push(obj)}
    }else if collecting{symbols.push(obj)}else{body.push(obj)}
  }
  if symbols.len()>0{new();line([主要符号表]);symbols.join()}
  let header()=context {
    let pg=here().page()
    let starts=query(<scnu-main-start>)
    let ends=query(<scnu-main-end>)
    if starts.len()>0 and ends.len()>0 and pg >= starts.first().location().page() and pg <= ends.first().location().page() and not gap(){
      let h=if calc.odd(pg){meta.title}else{[华南师范大学#degree#h(0pt)学位论文]}
      block(width:100%,stroke:(bottom:1.5pt),inset:(bottom:3pt),align(center,block({
        set par(first-line-indent:0pt,leading:2pt)
        text(h,size:10.5pt,font:face)
      })))
    }
  }
  [#metadata(none) <scnu-before-recto>]
  pagebreak(to:"odd",weak:true)
  set page(..sheet,numbering:"1",header:header(),header-ascent:8mm,footer:folio(),footer-descent:10mm)
  counter(page).update(1)
  [#metadata(none) <scnu-after-recto> #metadata(none) <scnu-main-start>]
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:10.5pt)
  let nr(n)={
    let app=counter("scnu-app").get().first()
    if app>0{numbering("A.1",app,n)}else{numbering("1.1",counter(heading).get().at(0,default:1),n)}
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:nr)
  show figure.where(kind:table):set figure(supplement:[表],numbering:nr)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(c=>c.func()==table.hline){
        let n=h.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          block(width:100%,inset:(bottom:5pt),line([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],size:12pt,below:3pt))
        })
        table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,stroke:none,
          table.header(continued,table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  let eq-number(n)={
    let app=counter("scnu-app").get().first()
    let x=if app>0{numbering("A-1",app,n)}else{numbering("1-1",counter(heading).get().at(0,default:1),n)}
    [(#x)]
  }
  show math.equation.where(block:true):set math.equation(numbering:eq-number,number-align:right)
  let started=false
  for item in body{
    if item.func()==heading and item.depth==1{
      if started{
        [#metadata(none) <scnu-before-recto>]
        pagebreak(to:"odd",weak:true)
        [#metadata(none) <scnu-after-recto>]
      }
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      started=true
    }
    item
  }
  [#metadata(none) <scnu-main-end>]
  new()
  let end(name,c,outlined:true)={
    new();heading(name,numbering:none,outlined:outlined);c
  }
  if slots.bibliography not in (none,[],[ ]) and "bibliography" in slots{end([参考文献],render-bib(slots.bibliography,size:12pt))}
  if "appendix" in slots{
    let k=counter("scnu-app")
    end([附　录],{
      let ix=0
      for it in nodes(slots.appendix){
        if it.func()==heading and it.depth==1{
          ix+=1
          k.update(ix)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          labeled(heading(level:2,numbering:none,[附录 #numbering("A",ix)　#it.body]),target:it.at("label",default:none))
        }else{it}
      }
    })
  }
  if not blind and "acknowledgements" in slots{end([致　谢],slots.acknowledgements)}
  if not blind and "publications" in slots{end([攻读#degree 学位期间取得的研究成果],slots.publications)}
  if not blind{
    if g("ai_pdf")!=""{
      new()
      page(..sheet,margin:0pt,numbering:"1",header:none,footer:none,[
        #show heading: _=>none
        #heading([使用人工智能工具声明],numbering:none)
        #place(top+left,image("/" + g("ai_pdf").trim("/",at:start),page:1,width:210mm,height:297mm))
        #place(bottom+center,dy:-15mm,folio())
      ])
    }else{
      new();line([华南师范大学学位论文（实践成果）]);heading([使用人工智能工具声明],numbering:none)
      {
      par([□ 本学位论文（实践成果）的研究与撰写过程使用了生成式人工智能辅助工具。使用的生成式人工智能工具名称：　　　　　　　　　，具体用途：　　　　　　　　　。论文中使用人工智能生成合成的内容均已在正文相关部分进行明确标注，并经人工核实其真实性和准确性。本人对论文全部内容的原创性、真实性、学术规范性承担全部责任，不存在由人工智能代写、伪造等学术不端行为。本人愿意接受审查与监督，违反本声明所产生的责任与后果，由本人独立承担。])
      v(12pt)
      par([□ 本学位论文（实践成果）的研究与撰写过程未使用任何生成式人工智能工具，论文中不存在任何人工智能辅助生成内容。本人愿意接受审查与监督，并独立承担相应责任和后果。违反本声明所产生的责任与后果，由本人独立承担。])
      v(21pt);align(right,[作者签名：　　　#linebreak()日　期：　年　月　日])
    }}
    new()
    if g("statement_pdf")!=""{
      page(..sheet,margin:0pt,numbering:"1",header:none,footer:none,[
        #show heading: _=>none
        #heading([原创性声明和授权使用声明],numbering:none)
        #place(top+left,image("/" + g("statement_pdf").trim("/",at:start),page:1,width:210mm,height:297mm))
        #place(bottom+center,dy:-15mm,folio())
      ])
    }else{
      [#show heading: _=>none
       #heading([原创性声明和授权使用声明],numbering:none)]
      line([华南师范大学学位论文原创性声明])
      par([本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确的方式标明。])
      par([本人完全意识到本声明的法律结果由本人承担。])
      v(19pt);align(right,[论文作者签名：　　　　　　#linebreak()日期：　　年　　月　　日])
      v(30pt);line([学位论文使用授权声明])
      par([本论文属于非涉密论文，本人完全了解华南师范大学有关收集、保留、使用学位论文的规定，即研究生在校攻读学位期间论文的知识产权单位属华南师范大学。学校有权保留学位论文并向国家主管部门或其指定机构送交论文的电子版和纸质版，有权将学位论文用于非赢利目的复制并允许论文进入学校图书馆、院系资料室被查阅和借阅，有权将学位论文的内容编入有关数据库进行检索，可以采用复印、缩印或其他方法保存学位论文。])
      v(20pt);align(center,[论文作者签名：　　　　　导师签名：　　　　　#linebreak()
        日期：　年　月　日　　　　日期：　年　月　日])
    }
  }
  if not blind and g("spine")==true{
    new()
    page(width:26mm,height:297mm,margin:(x:3mm,top:30mm,bottom:30mm),numbering:none,header:none,footer:none,{
      let chunks=(("华南师范大学"+degree+"学位论文",195pt),(meta.title,286pt),(author.join("、"),94pt),(g("season"),90pt))
      for (strv,h) in chunks{
        let chars=str(strv).clusters()
        let rows=int(calc.floor(h/18pt))
        let cols=calc.max(1,calc.ceil(chars.len()/rows))
        block(height:h,width:100%,align(center+top,grid(columns:(1fr,)*cols,column-gutter:2pt,
          ..range(0,chars.len(),step:rows).map(n=>grid(columns:(1fr,),rows:(18pt,)*calc.min(chars.len()-n,rows),
            ..chars.slice(n,calc.min(chars.len(),n+rows)).map(c=>align(center+horizon,text(c,font:zh-sans,size:12pt))))))))
      }
    })
  }
}
