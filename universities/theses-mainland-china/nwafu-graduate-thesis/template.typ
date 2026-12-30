#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let g(k) = meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let phd=g("doctoral")==true
  let prof=g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let face=latin-serif+zh-serif;let bold=zh-strong
  let geo=(paper:"a4",margin:(x:26mm,top:30mm,bottom:25mm))
  let leaf(c,fill:white)=page(..geo,header:none,footer:none,numbering:none,fill:fill,c)
  let next()=pagebreak(weak:true)
  let recto()={
    [#metadata(none)<nwafu-before-recto>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<nwafu-after-recto>]
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let blank(physical)=query(<nwafu-before-recto>).zip(query(<nwafu-after-recto>)).any(((a,b))=>a.location().page() < physical and physical < b.location().page()) or (not ("abstract" in slots or "abstract-en" in slots or "symbols" in slots or kids(slots.body).any(chapter)) and query(<nwafu-before-recto>).first(default:none)!=none and query(<nwafu-before-recto>).first().location().page()==physical)
  let t(c,n:12pt,f:face,w:"regular")=text(c,size:n,font:f,weight:w,top-edge:1em,bottom-edge:0pt)
  let centered(c,n:16pt,f:bold,w:"bold",lead:4pt)=block(width:100%,{
    set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    align(center,t(c,n:n,f:f,w:w))
  })
  let field(k,v,n:14pt,f:face)=(
    t(k,n:n,f:f),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),centered(v,n:n,f:f,w:"regular"))
  )
  let form(fields)=align(center,block(width:142mm,grid(columns:(37mm,1fr),column-gutter:3mm,row-gutter:6pt,align:left+horizon,..fields.flatten())))
  let caption-level=if phd{"Doctor"}else{"Master"}
  let degree-en=if phd and not prof{"Philosophy"}else{g("degree_en")}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if g("spine_only")==true and phd and not blind {
    let col(words,n:10.5pt)=stack(dir:ttb,..words.map(x=>box(height:n+1pt,width:n,align(center,t(x,n:n)))))
    let group(a,n)=if a.len()<=n{(a,)}else{a.chunks(n)}
    let grid-words(words,n)={
      let parts=group(words,n).rev()
      grid(columns:(auto,)*parts.len(),column-gutter:3pt,..parts.map(x=>col(x)))
    }
    return leaf(align(center,stack(dir:ttb,spacing:9mm,
      align(center,grid-words(meta.title.clusters(),29)),
      align(center,grid-words(names.join("、").clusters(),14)),
      col("西北农林科技大学".clusters()))))
  }
  leaf({
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,image("assets/seal.png",width:25mm));v(5mm)
    align(center,image("assets/wordmark.png",width:105mm));v(12mm)
    centered([#degree 学 位 论 文],n:27pt);v(16mm)
    centered(meta.title,n:22pt);v(1fr)
    form((field([培 养 单 位],p("college")),
      ..if prof{(field([专业学位类别],g("degree_category")),..if g("major")!=""{(field([专业学位领域],g("major")),)}else{()})}else{(field([学 科 专 业],g("major")),)},
      ..if blind{()}else{(field([论 文 作 者],names.join("、")),field([指 导 教 师],p("advisor")),
        ..if p("coadvisor")!=""{(field([合作指导教师],p("coadvisor")),)}else{()})}))
    v(14mm);centered(g("date"),n:14pt,f:face,w:"regular");v(8mm)
  })
  leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    let f=latin-serif
    centered([Dissertation Submitted to Northwest A\&F University#linebreak()in Partial Fulfillment of the Requirements#linebreak()for the #if prof{[Professional ]}Degree of#linebreak()#caption-level of #degree-en],n:14pt,f:f,w:"regular",lead:7pt)
    v(24mm)
    if g("title_en")!=""{centered(g("title_en"),n:22pt,f:f,lead:6pt)}
    v(1fr)
    form((field([Colleges:],p("college_en"),f:f),field([Major:],g("major_en"),f:f),
      ..if blind{()}else{(field([Candidate:],p("name_en"),f:f),field([Supervisor:],p("advisor_en"),f:f),
        ..if p("coadvisor_en")!=""{(field([Co-Supervisor:],p("coadvisor_en"),f:f),)}else{()})}))
    v(15mm);centered(g("date_en"),n:14pt,f:f,w:"regular");v(9mm)
  })
  leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:6pt,[分类号：#g("classification")],[学校代码：10712],[UDC：#g("udc")],
      if blind{[]}else{[研究生学号：#p("student_id")]},[密级：#g("secrecy")],[])
    v(16mm);centered([西北农林科技大学#degree#[]学位论文],n:18pt);v(12mm);centered(meta.title,n:22pt);v(13mm)
    if not blind {
      block[论文作者：#names.join("、")]
      block[指导教师：#p("advisor")]
      if phd and p("advising_group")!="" {block([指导小组：]);for z in p("advising_group").split("\n"){block(z)}}
      v(7mm);block[答辩委员会：]
      for z in p("defense_committee").split("\n"){if z!=""{block(z)}}
      v(9mm);block[答辩日期：#p("defense_date")]
    }
  })
  if not blind and p("fund_name")!=""{leaf(align(horizon,centered([本研究得到#p("fund_name")#if p("fund_number")!=""{[（编号：#p("fund_number")）]}资助。])))}
  let sign(c) = align(left,[#c 签名：　　　　　　　　　时间：　　　年　　　月　　　日])
  let blank-line(w)=box(width:w,stroke:(bottom:.5pt),height:7pt)
  if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
  else if g("international")==true{leaf({
    set text(font:latin-serif)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    centered([Northwest A\&F University#linebreak()Declaration on the Originality of Graduate Thesis],n:16pt,f:latin-serif)
    v(8pt)
    par([I hereby declare that the copy of my graduate thesis, which I have presented for consideration for my graduate degree, embodies the results of my own course of study and research, has been composed by myself and has been seen by my supervisor before presentation. The research data and results involved in the dissertation are in compliance with related rules of academic integrity. I shall bear all the consequences and legal responsibilities if any violation is found against the provision.])
    par([To the best of my knowledge, except for the parts acknowledged in the acknowledgement and footnotes, my dissertation does not contain research results published or written by others, nor does it contain materials used by any others or by myself for degrees or certificates already obtained from Northwest A\&F University or any other authorized institutions. Appreciations are given in the acknowledgement to my coworkers who have contributed related work to this dissertation.])
    v(5pt);block[Declared by (Name in print) #blank-line(52pt) (Signature) #blank-line(52pt) Date #blank-line(40pt)]
    v(8pt);centered([Supervisor’s Commitment of Graduate Student’s Dissertation],n:15pt,f:latin-serif)
    v(5pt);par([I confirm that the dissertation submitted by #blank-line(52pt) is the result of his or her independent research under my supervision. The research results in the dissertation are in compliance with related rules of academic integrity. If any violation is found against the provision, I am liable to related penalty and would bear supervisory responsibility.])
    block[Name of Supervisor (in print) #blank-line(52pt) (Signature) #blank-line(52pt) Date #blank-line(40pt)]
  })}
  else{leaf({
    set par(leading:6pt,spacing:6pt)
    centered([研究生学位论文的独创性声明]);v(8pt)
    par([本人声明：所呈交的学位论文是我个人在导师指导下独立进行的研究工作及取得的研究成果；论文中的研究数据及结果的获得完全符合学术道德的有关规定，如有违反，一切后果与法律责任均由本人承担。])
    par([尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得西北农林科技大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同事对本研究所做的任何贡献均已在论文的致谢中作了明确的说明并表示了谢意。])
    v(6pt);sign([研究生]);v(18pt);centered([导师指导研究生学位论文的承诺]);v(8pt)
    par([本人承诺：我的研究生　　　　　　所呈交的学位论文是在我指导下独立开展研究工作及取得的研究成果，并严格遵守学术道德的有关规定。如有违反，我愿接受按学校有关规定的处罚处理并承担相应导师连带责任。])
    v(6pt);sign([导师])
  })}
  if p("authorization_pdf")!=""{oni-embed-pdf-pages(p("authorization_pdf"),pages:(1,))}
  else if g("international")==true{leaf({
    set text(font:latin-serif)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    centered([Authorization to Use the Graduate Thesis],n:15pt,f:latin-serif)
    v(5pt);par([The intellectual property of this thesis belongs to Northwest A\&F University. The thesis’ author and supervisor hereby certify that Northwest A\&F University may keep the hardcopies as well as electronic copies of the thesis, and submit them to the relevant authorized departments or institutions for non-commercial purposes; The author of the thesis confirms that Northwest A\&F University authorizes this dissertation in total or in part to be compiled into the Full-text Database of Chinese Doctoral/Master’s Dissertations and the Full-text Database of Chinese Dissertations for publication while preserving related propriety rights.])
    par([The author of the thesis promises that Northwest A\&F University will be listed as the first author organization in any publication or research work related to this thesis after he or she graduates from Northwest A\&F University; He or she will be liable to related penalty and bear legal responsibility in accordance with the Copyright Law of People’s Republic of China and other relevant regulations.])
    par([Any other institutions and individuals (including the graduate student himself or herself) who keep different formats of this thesis should not, without authorization of this thesis’ supervisor, infringe its copyright by any means of reproduction, alteration, publication, renting, adaptation, etc. Copyright infringement shall be investigated and punished in accordance with the Copyright Law of People’s Republic of China and other relevant regulations.])
    par([(The confidential dissertation within the time of confidentiality is not permitted to be published, lent, copied, reprinted, scanned or reproduced by any means for keeping or compilation)])
    block[Student #blank-line(62pt) Date #blank-line(40pt)];block[Supervisor #blank-line(62pt) Date #blank-line(40pt)]
  })}
  else{leaf({
    set par(leading:6pt,spacing:6pt)
    centered([关于研究生学位论文使用授权的说明]);v(15pt)
    par([本学位论文的知识产权归属西北农林科技大学。本人及导师同意学校保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅；同意学校将本学位论文的全部或部分内容授权汇编录入《中国博士/硕士学位论文全文数据库》和《中国学位论文全文数据库》进行出版，并享受相关权益。])
    par([本人保证，在毕业离开（或者工作调离）西北农林科技大学后，发表或者使用本学位论文及其相关研究成果时，将以西北农林科技大学为第一署名单位，否则，愿意按《中华人民共和国著作权法》等有关规定接受处理并承担法律责任。])
    par([任何收存和保管本论文各种版本的其他单位和个人（包括研究生本人）未经本论文作者的导师同意，不得有对本论文进行复制、修改、发行、出租、改编等侵犯著作权的行为，否则，按违背《中华人民共和国著作权法》等有关规定处理并追究法律责任。])
    par([（保密的学位论文在保密期限内，不得以任何方式发表、借阅、复印、缩印或扫描复制保存）])
    v(6pt);sign([研究生]);v(4pt);sign([导师])
  })}
  let hno(..rest)={let ns=rest.pos();if ns.len()==1{[第#numbering("一",ns.first())章]}else{numbering("1.1",..ns)}}
  set heading(numbering:hno)
  show heading: hd=>context {
    let n=(16pt,15pt,14pt,12pt).at(hd.level - 1,default:12pt)
    let above=(40pt,20pt,10pt,0pt).at(hd.level - 1,default:0pt)
    let below=(20pt,10pt,0pt,0pt).at(hd.level - 1,default:0pt)
    let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(width:100%,sticky:true,above:above,below:below,{
      set par(leading:20pt - n,spacing:20pt - n,first-line-indent:0pt,justify:false)
      align(if hd.level==1{center}else{left},t(prefix+hd.body,n:n,f:bold,w:"bold"))
    })
  }
  let head(name,k)= [#metadata(name)#k]
  let latest(physical) = query(<nwafu-special>).filter(m=>m.location().page()<=physical).last(default:none)
  let running = context {
    let physical=here().page()
    counter(footnote).update(0)
    if not blank(physical) {
      let phase=query(<nwafu-body>).first(default:none)
      let body-page=phase!=none and phase.location().page()<=physical
      let hd=query(heading.where(level:1)).filter(z=>z.location().page()<=physical).last(default:none)
      let special=latest(physical)
      let caption=if calc.even(physical){[西北农林科技大学#degree#[]学位论文]}
        else if body-page and hd!=none and hd.location().page()>=phase.location().page(){
          if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)#hd.body]}
        }else if special!=none {special.value}else{[]}
      set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
      centered(caption,n:10.5pt,f:face,w:"regular");v(2pt);line(length:100%,stroke:1pt)
    }
  }
  let fol(s)=context if not blank(here().page()){align(center,t(counter(page).display(s),n:10.5pt,f:latin-serif))}
  let simple(c,en:false)={v(40pt);centered(c,f:if en{latin-serif}else{bold});v(20pt)}
  let front-heading(c,en:false) = {
    [#metadata(c)<nwafu-special>]
    place(top+left,{show heading: hide;heading(c,numbering:none)})
    simple(c,en:en)
  }
  set page(..geo,header:running,header-ascent:10mm,footer:fol("I"),numbering:"I",footer-descent:7.5mm)
  counter(page).update(1)
  if "abstract" in slots {
    front-heading([摘要]);slots.abstract
    if meta.keywords_list.len()>0{
      v(20pt);block({set par(first-line-indent:0pt);t([#strong([关键词：])#meta.keywords_list.join("；")],n:10.5pt)})
    }
  }
  if "abstract-en" in slots {
    next();set text(font:latin-serif,lang:"en")
    front-heading([ABSTRACT],en:true);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(20pt);block({set par(first-line-indent:0pt);t([#strong([KEY WORDS: ])#meta.keywords_en_list.join("; ")],n:10.5pt,f:latin-serif)})
    }
  }
  if kids(slots.body).any(chapter) {
    recto();[#metadata([目录])<nwafu-special>];simple([目录])
    show outline.entry: e=>link(e.element.location(),block(above:if e.level==1{6pt}else{0pt},below:0pt,{
      set text(font:if e.level==1{bold}else{face},size:12pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      pad(left:(e.level - 1)*1em,[#e.prefix()#h(.3em)#e.body()#h(.3em)#box(width:1fr,repeat[·])#h(.3em)#e.page()])
    }))
    outline(title:none,depth:3)
  }
  if "symbols" in slots {next();front-heading([主要符号对照表]);pad(left:1em,slots.symbols)}
  recto()
  set page(..geo,header:running,header-ascent:10mm,footer:fol("1"),numbering:"1",footer-descent:7.5mm)
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<nwafu-body>]
  let fc=figure.where(kind:image);let tc=figure.where(kind:table);let eq=math.equation.where(block:true)
  let ch=counter("nwafu-chapter");let app=counter("nwafu-appendix")
  let fn(n)=if app.get().first()>0{numbering("A.1",app.get().first(),n)}else{numbering("1-1",calc.max(1,ch.get().first()),n)}
  let en(n)=if app.get().first()>0{numbering("A-1",app.get().first(),n)}else{fn(n)}
  let zero()={for q in (fc,tc,eq){counter(q).update(0)}}
  let caption-en(f) = context {
    let at=query(tc).position(x=>x.location()==f.location())
    let label=g("captions_tables_en").split("\n").at(at,default:"")
    if label!="" and f.caption!=none {
      if f.numbering!=none{centered([Table #numbering(f.numbering,..counter(tc).at(f.location()))#h(.55em)#label],n:10.5pt,f:latin-serif,w:"regular")}
      else{centered(label,n:10.5pt,f:latin-serif,w:"regular")}
    }
  }
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  show figure.caption:set block(above:10pt)
  show fc:set figure(supplement:[图],numbering:fn)
  show tc:set figure(supplement:[表],numbering:fn)
  show tc:set figure.caption(position:top)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  show tc: f => {
    show figure.caption: x=>{x;caption-en(f)}
    show table: t => {
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(q=>q.func()==table.hline){
        let cols=hdr.children.len()
        let cont=table.cell(colspan:cols,inset:0pt,context if here().page()>f.location().page(){
          block(width:100%,inset:(bottom:5pt),centered([表 #numbering(f.numbering,..counter(tc).at(f.location()))（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:(1fr,)*cols,align:t.align,inset:t.inset,stroke:none,
          table.header(cont,table.hline(stroke:1.5pt),..hdr.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  show eq:set math.equation(numbering:n=>[（#en(n)）],number-align:right)
  set footnote(numbering:n=>if n<=20{str.from-unicode(9311+n)}else{str(n)})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  let started=false
  for x in kids(slots.body) {
    if chapter(x){if started{next()};v(40pt);started=true;ch.step();zero()}
    x
  }
  let part(h,c)={next();v(40pt);heading(h,numbering:none);c}
  let bib=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[],[ ]) {
    let group= ("zh","en","ja")
    let entries=group.map(k=>bib.filter(r=>r.lang==k)).flatten()+bib.filter(r=>not group.contains(r.lang))
    part([参考文献],{
      set text(size:10.5pt)
      slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:entries,leading:5.5pt,entry-spacing:8.5pt,hanging-indent:2em)
    })
  }
  if "appendix" in slots{
    let xs=kids(slots.appendix)
    if not xs.any(chapter){app.update(1);zero();part([附录A],xs.join())}
    else {
      let i=0
      let k=xs.position(chapter)
      let xs=if k>0{
        let pre=xs.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(xs.at(k),)+pre+xs.slice(k+1)
      }else{xs}
      for x in xs{
        if chapter(x){i+=1;next();v(40pt);app.update(i);zero();counter(heading).update((i,0));keep-label(x,heading([附录#numbering("A",i)#h(1em)#text(size:0pt)[ ]#x.body],numbering:none))}
        else if x.func()==heading{keep-label(x,heading(x.body,level:x.at("depth",default:x.at("level",default:1)),numbering:"A.1"))}
        else{x}
      }
    }
  }
  if not blind and "acknowledgements" in slots{part([致谢],slots.acknowledgements)}
  if not blind and ("biography" in slots or "publications" in slots){
    part([个人简历],{slots.at("biography",default:[]);slots.at("publications",default:[])})
  }
}
